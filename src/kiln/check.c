// check.c - what a program can be caught of before any code is generated: names, call
// arity against the builtin table, and the errors a later task adds here (escape and
// move rules, the borrow contracts, redefinition). Anything this pass rejects never
// reaches emit.c.

#include "kiln.h"

int nerr;
int mainseen;       // one of the sources this run defined main (the driver asks at the end)
int needsargs;      // a call named argc or arg: emit saves the two words the runners
                    // pushed before entry (the pattern is Sym.used: the check answers,
                    // the bill is paid in the image, only when a program names them)
int chk_depth;      // while bodies open around the node being checked (break/continue)
int chk_arg;        // 1 while checking a call's direct arguments: the borrow position
struct Fn *chkfn;   // the function whose body is being checked (check_program sets
                    // it per function): the NRet arm reads its declared return type
int borret;         // the -> &T law's per-function witness: a return did hand back
                    // a borrow; check_program asks it when the body is done
int bufret;         // the -> buf witness (phase 9 law 2), the same pattern
int chk_litfresh;   // 1 while checking a FRESH struct-literal build (a let): the
                    // one context whose field words may be struct calls (the
                    // binding law's literal position: each call writes its own
                    // field slot). A store, an argument or a return literal is
                    // not fresh: a call word there is the bind-first refuse.
struct Sym *regchk[64];   // the region blocks open at the node being checked (check)
int regchkn;              // borrows and escape rules read this stack
int reggen;               // review-fix F1: the monotonic open-region generation -
                          // every region OPEN is a fresh instance (a function-local
int reggenv[64];          // epoch). reggenv is regchk's IDENTITY row: a region's
                          // generation is its identity, its depth is only its shape

// NAME.kiln:LINE: msg, on stderr. Every error counts: the driver stops when the
// count is not 0, so a program with an error never runs. The line goes out in
// pieces: srcname is whatever argv gave and msg can carry a full name, and the
// subset has no length-bounded sprintf to size a whole-line buffer against.
int kerr(int ln, char *msg) {
  char m[32];
  kwrite2(srcname);
  sprintf(m, ":%d: ", ln);
  kwrite2(m);
  kwrite2(msg);
  kwrite2("\n");
  nerr = nerr + 1;
  return nerr;
}

// a fn of this source, or of one of the sources before it (each source is parsed,
// checked and emitted on its own; ld ties the objects together)
struct Fn *fn_find(char *nm) {
  struct Fn *f;
  f = fnlist;
  while (f) { if (!strcmp(f->name, nm)) return f; f = f->next; }
  f = prevfns;
  while (f) { if (!strcmp(f->name, nm)) return f; f = f->next; }
  return 0;
}

// the length of a call's argument list (the NBlock cells parse built)
int arg_count(struct Node *a) { int n; n = 0; while (a) { n = n + 1; a = a->b; } return n; }

// The move table: the owned names of the function being checked, walked
// statement by statement. Only names that can own a block get an entry - a
// let bound to a fresh Buf or struct, and owned parameters; borrows, statics
// and arrays never enter, they have their own rules. dep is the binding's
// regchkn: the rebind region rule (rebind_region) is what reads it.
#define LIVE 0
#define MOVED 1
char *mvname[64];
int mvn;
int mvstate[64];
int mvline[64];
int mvdep[64];

// The walk context of the branch and loop rules. mvsnap is a stack of mvstate
// copies, one row per if being checked (mvlsnap the move lines with them: a
// joined or propagated move must still cite its own line): 16 levels x 64
// entries, flat because the committed cc's subset has no multi-dim arrays.
// mvsp counts the rows in use; mvnlev remembers the table's size at each
// snapshot, so a name an arm binds anew joins from the arms only, never from
// stale stack. mvesc is the loop rule's sticky escape set (see the NWhile
// comment); mvesave/mvessp stack it per loop level - a slot would do for one
// loop, but with three nested the third entry overwrites the first loop's
// saved marks.
int mvsp;
int mvsnap[1024];
int mvlsnap[1024];
char *mvnsnap[1024];     // phase 11 law 4b: the branch rows learn keys - the NAME
int mvdsnap[1024];       // and DEP columns snapshot beside state and line, so
int mvnlev[16];          // mv_pop restores the entry state COMPLETELY and then
                         // truncates mvn to the arm level: an entry the then
                         // arm BORE must not poison the else arm
// phase 14: the borrow columns ride the SAME 16x64 snapshot machinery (the
// L5 ruling: no Sym pointer is ever stored - a tether is a name + the row +
// the bind-line it was taken at, all re-resolved at USE, because rows and
// Sym slots are both reused while heap is not).
int mvcbl[64];           // line of the row's CURRENT bind (law 2: a tether
                         // whose target bound again is a dead tether)
int mvbflag[64];         // the row's BORROW flavour: 1 a shared (read-only)
                         // bound borrow, 2 a writable one (phase 15: the arrow
                         // of the -> & / -> &mut call stamps it); every reader
                         // but the rights doors reads truthiness (the named door).
                         // Law 3's region guard is the SAME int's second bit -
                         // 3 shared+guard, 4 writable+guard - so a guarded row
                         // keeps its tethers AND its region; mv_flavour_name
                         // normalises 3/4 back to 1/2 for the doors, and
                         // mv_region_guarded is the only reader that asks (R3's
                         // exemption in region_open). No second table: .bss is
                         // the budget here.
char *mvbteth[64];       // struct Bth * : what the borrow's call lent (law 1),
                         // an immutable amalloc'd list prepended at bind
int mvrgen[64];          // review-fix F1: the IDENTITY of the region the row was
                         // bound in (the open-region generation; 0 = no region).
                         // The depth compare laundered: a fresh or sibling region
                         // at the bind's depth passed a closed one (out=[33],
                         // the read lied out=[9])
int mvblp[64];           // review-fix F5: the loop nesting (chk_depth) AT THE
                         // BIND - a borrow born in a loop body is never born for
                         // a use outside it (the never-ran loop is the d18
                         // SIGSEGV shape)
int mvbsnap[1024];
char *mvbtsnap[1024];
int mvclsnap[1024];
int mvrgsnap[1024];      // the F1/F5 columns ride the same 16x64 row
int mvblsnap[1024];
int mvsave[1024];      // the then arm's end state, one row per active branch
int mvlsave[1024];     // ... and its move lines, so the join cites the arm
int mvbody[64];        // the loop body's walk moved this name (the loop rule)
int mvesc[64];         // moved where a break/continue escapes (sticky)
int mvesave[1024];     // the enclosing loop's mvesc, one row per loop level
int mvessp;            // rows in use
int chk_ifn;           // if arms entered around the node being checked
int chk_top;           // 1 while checking the loop body's direct statement list
int chk_loop;          // 1 anywhere inside a loop body walk
int mv_secondwalk;     // 1 during a loop's one bounded re-entry walk: that
                       // walk models a genuine second pass on a SHADOW copy
                       // of the state (saved below, restored after), so a
                       // body-top re-own revives during it while code after
                       // the loop never sees the walk's bookkeeping
long mvssav[10 * 64];  // the shadow save: mvstate, mvline, mvesc, mvdep,
int mvsnav;            // mvbody, mvcbl, mvbteth, mvbflag, mvrgen, mvblp (64
                       // each, in that order) and mvn. LONG, not int: the
                       // mvbteth column round-trips a POINTER, and the host
                       // (gcc) build has 8-byte pointers - smuggled through
                       // an int the restore handed back half of one (the
                       // sign-extended 0xffffffff........ that bth_alive
                       // then walked into). The committed cc aliases long
                       // to int, so the board's save is the same four-byte
                       // round-trip it always was: the .bin does not move.

int mv_find(char *nm) {
  int i;
  i = 0;
  while (i < mvn) { if (!strcmp(mvname[i], nm)) return i; i = i + 1; }
  return -1;
}

// ---- phase 14: the tether on a bound borrow name (the named door) ----------
// The let-bound name of a `-> &` call carries what its call lent, as a list
// of {name, row, bind-line} triples RESOLVED AT USE, never a Sym pointer:
// Sym slots and mv rows are both reused, the heap list is not (L5). The list
// rides the move machinery exactly like the other columns - snapshot on the
// branch rows, stash for the join, shadow save in the loop's re-entry walk -
// and the name is dead the moment any tether is: the target moved (law 1),
// rebound (law 2) or left its region (law 3, the tether being the lifetime).
// A tether to something with no row (a static, or the {static} marker of a
// by-value-only or zero-param call) never dies by a move; R3 keeps such a
// name under the ORDINARY region rule (an empty marker set is no tether).
struct Bth { char *nm; int row; int cbl; int gen; struct Bth *next; };

struct Bth *bth_new(char *nm, int row, int cbl, int gen, struct Bth *next) {
  struct Bth *b;
  b = (struct Bth *)amalloc(sizeof(struct Bth));
  b->nm = nm;
  b->row = row;
  b->cbl = cbl;
  b->gen = gen;
  b->next = next;
  return b;
}

// the row of a live bound-borrow NAME (not a callee parameter: an owned
// parameter owns its copy under its own law, and a & parameter was never a
// let binding - neither has a borrow row).
int mv_borrowed_name(char *nm) {
  int i;
  i = mv_find(nm);
  return i >= 0 && mvbflag[i];
}

int mv_borrowed(struct Sym *s) {
  return s && mv_borrowed_name(s->name);
}

// phase 15 law 4: the ROW FLAVOUR (1 shared, 2 writable) for the doors that
// must tell the two apart - the arrow stamps it, every other reader rides
// mv_borrowed's truthiness and sees a borrow either way. 0: not a borrow row.
// Law 3's SECOND bit is normalised away HERE (fix 2): the flag carries the
// region guard as 3 (shared + guard) and 4 (writable + guard), so a guarded
// row reads to the doors as exactly the flavour its arrow stamped - no door
// changes and no pinned wording moves.
int mv_flavour_name(char *nm) {
  int i;
  i = mv_find(nm);
  if (i < 0) return 0;
  if (mvbflag[i] >= 3) return mvbflag[i] - 2;
  return mvbflag[i];
}
int mv_flavour(struct Sym *s) {
  return s && s->name ? mv_flavour_name(s->name) : 0;
}

// phase 15 law 3 (fix 2): is this row REGION-GUARDED - does its bind region
// judge it EVEN THOUGH it captured tethers? An owned-parameter callee's result
// might name the block that moved in (the caller cannot see which argument the
// result aliases), so the row is guarded by BOTH laws and dies at the EARLIER
// death: the tether deaths of law 1 AND the closing of the region it was bound
// in. The guard is the third bit of the mvbflag encoding (3 shared+guard,
// 4 writable+guard); mv_flavour_name hides it from the rights doors, and this
// is the ONE reader that asks for it: R3's tether exemption in region_open.
int mv_region_guarded(char *nm) {
  int i;
  i = mv_find(nm);
  if (i < 0) return 0;
  return mvbflag[i] >= 3;
}

// the tether set of a name, or 0: gone when the row is no longer a live
// bound borrow (a rebind clears the flag; a join kill keeps it, law 4).
struct Bth *mv_tether_set(char *nm) {
  int i;
  i = mv_find(nm);
  if (i < 0 || !mvbflag[i]) return 0;
  return (struct Bth *)mvbteth[i];
}

// law 6's corollary, completed (fix 2): the region half of the name doors'
// liveness question, SILENT. region_open below makes this decision and SPEAKS
// the refusal; a rights door must only ASK it, because the walk that reached
// the row already printed the region sentence and a dead row's problem is
// death, not permissions. region_open IS this predicate plus its sentence -
// one decision, so a door can never disagree with the name doors about what
// live means.
int region_closed_s(struct Sym *s) {
  int i;
  if (!s || s->isparam || s->isstatic) return 0;
  if (mv_tether_set(s->name) && !mv_region_guarded(s->name)) return 0;
  if (s->kind != KBuf && s->kind != KArrByte && s->kind != KArrInt && s->kind != KStruct
      && !is_arr_struct(s))                 // a struct array lives in a region like
    return 0;                               // any other array (is_arr_struct: a KConst
  if (!s->rgen) return 0;                   // shares the number and lives at file
  i = 0;                                    // scope). Review-fix F1: the compare is
  while (i < regchkn) {                     // the region's IDENTITY (its generation
    if (reggenv[i] == s->rgen) return 0;    // on the open stack), not its depth: a
    i = i + 1;                              // fresh or sibling region opens at the
  }                                         // closed one's depth and laundered the
  return 1;                                 // ordinary rule too (the r3a shape)
}

// review-fix F1: the region channel compares IDENTITY, not depth. The tether
// carries the open-region GENERATION its target was bound in (0: no region,
// closes only with the function); alive means that region INSTANCE is still
// on the open stack. A fresh or sibling region opens at the same DEPTH as a
// closed one - the depth compare passed both (the review laundered out=[33],
// and a laundered read lied: out=[9]); an identity has no siblings.
int bth_region_open(struct Bth *t) {
  int i;
  if (t->gen == 0) return 1;
  i = 0;
  while (i < regchkn) { if (reggenv[i] == t->gen) return 1; i = i + 1; }
  return 0;
}

// a tether lives while its target does: the same row (not truncated away),
// never moved, bound at the same let, its region INSTANCE still open, born
// no deeper in the loop nest than this use (F5: a never-born name is never
// readable), and - review-fix F2 - TRANSITIVELY: a tether that is itself a
// bound borrow lives only while its OWN tethers do (m3 laundered b04 one
// hop per borrow: the tether row never moves, but what IT borrowed did).
// The walk is UNCONDITIONALLY finite and cycle-free: a tether's target is
// a row that was BORN BEFORE the tether's own bind (rows and tethers are
// born after theirs), and the capture skips the one shape that broke that
// order - the self-link, a tether resolving to the row being bound (`let aa
// = idp(&aa);`, error path only, mv_tether_capture) - so no link ever points
// a row back at its own list and every chain strictly descends in birth.
int bth_alive(struct Bth *t) {
  struct Bth *u;
  int j;
  j = mv_find(t->nm);
  if (t->row < 0) return j < 0;          // the marker: dead only if the name
                                          // itself vanished from the table
  if (j < 0) return 0;                   // the row is gone: a rebound target
  if (mvstate[j] == MOVED) return 0;
  if (j != t->row) return 0;
  if (t->cbl >= 0 && mvcbl[j] != t->cbl) return 0;
  if (!bth_region_open(t)) return 0;     // the lend's region instance closed
  if (mvblp[j] > chk_depth) return 0;    // the loop's edge: deeper-born dead here
  if (mvbflag[j]) {                      // F2: the chain speaks through
    u = (struct Bth *)mvbteth[j];
    while (u) { if (!bth_alive(u)) return 0; u = u->next; }
  }
  return 1;
}

// the first dead link of a tether CHAIN speaks (into the caller's m): a
// move, a region exit, a loop exit or a rebound - law 1's "read-only name
// tethered to its call's lends". The link's own death answers only after
// its chain is clean: the ROOT's story is the true one (bb through aa
// after pt moved says 'pt' was moved, not 'aa' was rebound).
int bth_speak(struct Bth *t, char *nm, int ln, char *m) {
  struct Bth *u;
  int j;
  if (bth_alive(t)) return 0;
  j = mv_find(t->nm);
  if (j >= 0 && mvbflag[j]) {            // a chain link: its tether set died
    u = (struct Bth *)mvbteth[j];        // (or its own region/loop did) -
    while (u) {                          // walk down before answering with
      if (bth_speak(u, nm, ln, m)) return 1;
      u = u->next;
    }
  }
  if (j >= 0 && mvstate[j] == MOVED) {
    sprintf(m, "borrow '%s' is dead: '%s' was moved (moved at line %d)",
            nm, t->nm, mvline[j]);
    return 1;
  }
  if (j >= 0 && !bth_region_open(t)) {
    sprintf(m, "borrow '%s' is dead: '%s' left its region (line %d)",
            nm, t->nm, ln);              // the USE line: the pin comments cite
    return 1;                            // it likewise (the review's MINOR)
  }
  if (j >= 0 && mvblp[j] > chk_depth) {  // F5: born in a loop body, used at
    sprintf(m, "borrow '%s' is dead: '%s' was bound in a loop body (line %d)",
            nm, t->nm, mvcbl[j]);        // outer nesting: it may never have
    return 1;                            // been born at all
  }
  sprintf(m, "borrow '%s' is dead: '%s' was rebound (line %d)",
          nm, t->nm, (j >= 0) ? mvcbl[j] : 0);
  return 1;
}

// the first dead tether speaks: every link of the name's own set, then 0.
int mv_teth_dead(char *nm, int ln, char *m) {
  struct Bth *t;
  int j;
  j = mv_find(nm);
  if (j < 0 || !mvbflag[j]) return 0;
  t = (struct Bth *)mvbteth[j];
  while (t) {
    if (bth_speak(t, nm, ln, m)) return 1;
    t = t->next;
  }
  return 0;
}

// the gate every read of a bound borrow passes (mv_use AND the contract
// loop's toll, F4: a join-killed row must not read through the B/S mark arm
// either): dead by the join, dead outside its loop body (F5), or dead by
// any tether - the three deaths of law 1's read-only name.
int mv_borrow_gate(char *nm, int ln, char *m) {
  int i;
  i = mv_find(nm);
  if (i < 0 || !mvbflag[i]) return 0;
  if (mvstate[i] == MOVED) {
    sprintf(m, "borrow '%s' must borrow the same thing on every path"
               " (branch at line %d)", nm, mvline[i]);
    return 1;
  }
  if (mvblp[i] > chk_depth) {            // F5, the direct form of the sentence
    sprintf(m, "borrow '%s' was bound in a loop body (line %d)",
            nm, mvcbl[i]);
    return 1;
  }
  return mv_teth_dead(nm, ln, m);
}

// the tether capture at the bind (law 1): every &/&mut argument of THIS call
// tethers the new name, by its root spelling (&a[i] tethers "a": the element
// shares the array's block and the array never moves); by-value arguments
// lend nothing and get no entry; a zero-parameter callee borrows nothing, so
// the name rides one {static} marker and lives as long as the program does.
// A tether that resolves to the row being bound is NOT recorded: `let aa =
// idp(&aa);` resolves &aa to the row the bind itself has just opened (the
// name error has already spoken and the walk carries on), and a link to the
// row's own tether list would send law 2's transitive walk around it
// forever - the checker core-dumped where it owes an exit 1. Legal cycles
// cannot reach here at all, because parsing blocks a name's second binding
// in one function ("redefinition of a name in this function"), so skipping
// the self-link touches the error path only: the name stays a borrow row
// with nothing tethered, and the refusal that is already out is the answer.
int mv_tether_capture(struct Node *call, struct Fn *g, int row) {
  struct Node *arg;
  struct Node *t;
  char *nm;
  int j;
  if (row < 0) return 0;
  if (sym_count(g->params) == 0) {
    mvbteth[row] = (char *)bth_new("{static}", -1, -1, 0, 0);
    return 0;
  }
  arg = call->a;
  while (arg) {
    if (arg->a && arg->a->kind == NBorrow) {
      nm = arg->a->s;                     // the bare &name: the name itself
      if (arg->a->a) {                    // &place: the ROOT's spelling rides
        t = arg->a->a;
        while (t && t->kind != NVar) t = t->a;
        if (t) nm = t->s;
      }
      j = mv_find(nm);
      if (j != row) {                    // the self-link skip (see above)
        mvbteth[row] = (char *)bth_new(nm, j, (j >= 0) ? mvcbl[j] : -1,
                                       (j >= 0) ? mvrgen[j] : 0,   // F1: the
                                       (struct Bth *)mvbteth[row]);  // target's
      }                                // region identity rides the capture;
    }                                  // the use compares it, open-stacked
    arg = arg->b;
  }
  return 0;
}

// The signature half of the tether law's one conservative edge (review d1/d4,
// corrected by fix 2): a borrow-returning fn with at least one OWNED (by-value)
// parameter is REGION-GUARDED whatever else its arguments are. The call site
// cannot tell which argument the result aliases - law 3 makes an owned param a
// legal referent (return &mut q.b;) and a &-param is one too - so the argument
// list cannot classify the row; the callee's signature can. An owned param says
// the result MIGHT name the block that moved in, so the row takes the region
// rule AS WELL AS its tethers: it dies at the EARLIER of the two deaths. It is
// NOT exempt from the tether capture - dropping the capture was the first fix
// and it deleted the move death, trading one guard for the other. A lend
// argument next to the owned one buys no immunity; a signature of lends and
// scalars alone keeps today's capture and today's tether law, unchanged.
int fn_has_owned_param(struct Fn *g) {
  struct Sym *p;
  p = g->params;
  while (p) {
    if (p->kind == KStruct || p->kind == KBufOwn) return 1;
    p = p->next;
  }
  return 0;
}

// a fresh owned binding, or a re-owning that revives a moved name (the old
// block is abandoned: the documented leak model, as with growth). A full
// table is an error, not a silent ceiling: an untracked 65th name would
// accept its double uses without a word.
int mv_bind(char *nm, int dep, int ln) {
  char m[64];
  int i;
  i = mv_find(nm);
  if (i < 0 && mvn < 64) { i = mvn; mvn = mvn + 1; mvname[i] = nm; }
  if (i < 0) {
    sprintf(m, "too many owned values in one function to track moves");
    kerr(ln, m);
    return -1;
  }
  mvstate[i] = LIVE;
  mvline[i] = 0;                       // a fresh owner: the next move cites itself
  mvdep[i] = dep;
  mvrgen[i] = regchkn ? reggenv[regchkn - 1] : 0;   // F1: the region INSTANCE
  mvblp[i] = chk_depth;                // F5: the loop nest at THIS binding
  mvcbl[i] = ln;                       // phase 14: identity of THIS binding (a
  mvbflag[i] = 0;                      // tether cites the bind it was taken at);
  mvbteth[i] = 0;                      // every rebind is a fresh owned binding
  if (chk_top && !chk_ifn) mvbody[i] = 0;   // a re-own at the loop body's top
  return i;                                // statement level revives the name
}                                          // on every pass (the loop rule)

// a fresh binding revives the NAME: the old value is gone with its region,
// the table must not still mourn it. Every NLet path that does not reach
// mv_bind calls this (the scalar tail, NArrNew, the array clone); a re-owning
// mv_bind already revives. Names are unique in every program legal today, so
// no old program ever finds an entry here.
int mv_reset(struct Sym *s) {
  int i;
  if (!s) return 0;
  i = mv_find(s->name);
  // mv_reset IS a re-own, so it carries mv_bind's guarded clear: a re-own at
  // the loop body's top statement level revives the name on every pass (the
  // loop rule), and the exit rule must not re-mark it MOVED from the old
  // owner's marks - an escape that broke out with the OLD value mourns a
  // different owner, the same bug class Mechanism 4 forbids.
  if (i >= 0) {
    mvstate[i] = LIVE;
    mvline[i] = 0;
    mvdep[i] = regchkn;
    mvrgen[i] = regchkn ? reggenv[regchkn - 1] : 0;   // the re-own's own region
    mvblp[i] = chk_depth;                             // and loop nest (F1/F5)
    mvcbl[i] = -1;                     // rebind law: a tether bound at another
    mvbflag[i] = 0;                    // let is now dead, and a borrow name
    mvbteth[i] = 0;                    // rebound as a scalar is no borrow row
    if (chk_top && !chk_ifn) { mvbody[i] = 0; mvesc[i] = 0; }
  }
  return 0;
}

// phase 16 law 3: the SILENT half of "this PLAIN name's row is dead by
// move", split off mv_use's decision the way phase 15 split region_open
// into region_closed_s: one decision, one speaking literal, and the
// speaker is mv_use below. The contract loop's form tests ride this so a
// dead row's death sentence is never followed by a form sentence. A borrow
// row answers 0 here: its death door is the phase-14/15 gate, not this row.
int mv_dead_plain_s(struct Sym *s) {
  int i;
  if (!s) return 0;
  if (mv_borrowed(s)) return 0;
  i = mv_find(s->name);
  if (i < 0) return 0;
  return mvstate[i] != LIVE;
}

// reading a moved name is the use-after-move error, at every use site; a name
// with no entry (a borrow, a static, an array) answers silently. A BORROW row
// (phase 14) reads while its tethers live: a MOVED borrow row died at a join
// (only a join moves a borrow: the move doors refuse it), and a dead tether
// is law 1's "read-only name tethered to its call's lends" speaking.
int mv_use(struct Node *nd, struct Sym *s) {
  char m[2 * NAMEMAX + 128];    // law 5 (phase 28): the tether sentence names
                                // TWO names - the borrow and its tether
  int i;
  if (!s) return 0;
  i = mv_find(s->name);
  if (i >= 0 && mvbflag[i]) {              // phase 14: the gate - join death,
    if (mv_borrow_gate(s->name, nd->line, m))   // F5's loop edge, then every
      return kerr(nd->line, m);                 // tether (the gate also speaks
    return 0;                                   // for the F5 direct form)
  }
  if (i < 0 || mvstate[i] == LIVE) return 0;
  sprintf(m, "use of '%s' after it was moved (moved at line %d)", s->name, mvline[i]);
  return kerr(nd->line, m);
}

// the name moves: the line of the first move sticks (a second move is itself
// a use, and mv_use reported it before this runs)
int mv_move(struct Sym *s, int ln) {
  int i;
  if (!s) return 0;
  i = mv_find(s->name);
  if (i < 0) return 0;
  mvstate[i] = MOVED;
  if (mvline[i] == 0) mvline[i] = ln;
  if (chk_loop) mvbody[i] = 1;         // the loop body's walk saw this move:
  return 0;                            // the loop rule poisons at the exit
}

// The branch snapshot (the if's arms are checked against copies of the table,
// joined at the end). The rows are the branch-tracking budget: past them the
// compile gets an error, because the old linear fallback UNDER-reported (a
// then-move plus an else-re-own sailed through it).
int mv_push(int ln) {
  int i; int b;
  if (mvsp >= 16) {
    kerr(ln, "more than 16 nested branches to track moves here");
    return 0;
  }
  b = mvsp * 64;
  i = 0;
  while (i < 64) {                     // the lines ride along: an entry MOVED
    mvsnap[b + i] = mvstate[i];        // at the if keeps its pre-if move line
    mvlsnap[b + i] = mvline[i];        // through the arms and the join
    mvnsnap[b + i] = mvname[i];        // and so do the keys and the region
    mvdsnap[b + i] = mvdep[i];         // deps (law 4b: the pop is complete)
    mvbsnap[b + i] = mvbflag[i];       // phase 14: and the borrow columns - a
    mvbtsnap[b + i] = mvbteth[i];      // tethered name that crosses a branch
    mvclsnap[b + i] = mvcbl[i];        // restores COMPLETELY for the else arm
    mvrgsnap[b + i] = mvrgen[i];       // F1/F5: region identity and loop nest
    mvblsnap[b + i] = mvblp[i];        // ride the same complete row
    i = i + 1;
  }
  mvnlev[mvsp] = mvn;
  mvsp = mvsp + 1;
  return 1;
}

// the then arm's end state, with its lines: a joined move cites its own.
// Phase 11 law 4b: the NAME and DEP columns ride the row too - the join
// merges the entries the arms BORE by name, so the then arm's appended
// keys must survive mv_pop's truncation of mvn (names are immutable, but
// the else arm re-uses the freed indices with different keys). mvnstash
// remembers where each active branch's then arm table ended.
char *mvnsave[1024];
int mvdsave[1024];
int mvbsave[1024];     // phase 14: the borrow columns stash beside them, so
char *mvbtsave[1024];  // a tethered name survives the arms' bookkeeping exactly
int mvclsave[1024];
int mvrgsave[1024];    // F1/F5: the region identity and loop nest ride the
int mvblsave[1024];    // stash row too (the arm's truth, joined by name)
int mvnstash[16];      // one row per active branch, like mvsnap
// the join's merged arm-borne rows, re-appended once by name (law 4b):
// flat rows beside the stash, the same single-slot pattern as mvsave
char *mvjname[64];
int mvjst[64];
int mvjln[64];
int mvjdep[64];
int mvjb[64];          // ... and the borrow flag rides the merge rows too:
                       // law 4 per review-fix F4 is ABSOLUTE at the merge -
                       // every arm-borne borrow row dies there (the both-arms
                       // bind shares the join SLOT mechanism, measured broken
                       // for ANY bound name: deferred with join-slot
                       // unification). The tether compare that once judged
                       // the join is deleted law; the tether POINTER still
                       // rides so a killed row keeps answering with the
                       // borrow wording (mv_tether_set exemption, the pinned
                       // join message) exactly as before
char *mvjbt[64];       // the tether pointer and bind line of the merge row
int mvjcl[64];         // (rides only: nothing compares them any more)
int mv_stash(void) {
  int i; int b;
  b = (chk_ifn - 1) * 64;              // chk_ifn counts active if arms
  i = 0;
  while (i < 64) {                     // slots past the entry's table answer 0
    mvsave[b + i] = 0;                 // (the arms' own bindings join from the
    mvlsave[b + i] = 0;                // arms alone): no stale stack in the
    mvnsave[b + i] = 0;
    mvdsave[b + i] = 0;
    mvbsave[b + i] = 0;
    mvbtsave[b + i] = 0;
    mvclsave[b + i] = 0;
    mvrgsave[b + i] = 0;
    mvblsave[b + i] = 0;
    if (i < mvn) {
      mvsave[b + i] = mvstate[i];
      mvlsave[b + i] = mvline[i];
      mvnsave[b + i] = mvname[i];
      mvdsave[b + i] = mvdep[i];
      mvbsave[b + i] = mvbflag[i];
      mvbtsave[b + i] = mvbteth[i];
      mvclsave[b + i] = mvcbl[i];
      mvrgsave[b + i] = mvrgen[i];
      mvblsave[b + i] = mvblp[i];
    }
    i = i + 1;
  }
  mvnstash[chk_ifn - 1] = mvn;
  return 0;
}

// back to the entry state for the else arm, lines included: an entry MOVED
// at the if keeps the line of that pre-if move (the arm that re-owned it
// reset it, the join's skip path must still cite it). A live entry's line
// goes back to 0 too: a move the then arm made must not be cited by a join
// that this side's walk decided nothing about.
int mv_pop(void) {
  int i; int b;
  mvsp = mvsp - 1;
  b = mvsp * 64;
  i = 0;
  while (i < mvnlev[mvsp]) {
    mvstate[i] = mvsnap[b + i];
    mvline[i] = mvlsnap[b + i];
    mvname[i] = mvnsnap[b + i];        // the keys snap back too (names are
    mvdep[i] = mvdsnap[b + i];         // immutable, so this only re-fits the
    mvbflag[i] = mvbsnap[b + i];       // phase 14: the borrow columns and the
    mvbteth[i] = mvbtsnap[b + i];      // bind line ride the same row (a tether
    mvcbl[i] = mvclsnap[b + i];        // compares and dies AT use, per L5)
    mvrgen[i] = mvrgsnap[b + i];       // F1/F5: region identity and loop nest
    mvblp[i] = mvblsnap[b + i];        // restore with the rest of the row
    if (mvstate[i] == LIVE) mvline[i] = 0;
    i = i + 1;
  }
  mvn = mvnlev[mvsp];                  // law 4b: the arm level is the table -
  return 0;                            // what the then arm BORE joins from the
}                                      // stash rows only (mv_stash saved their
                                       // names), never as stale stack

// ---------------------------------------------------------------- law 1: the
// table keys PLACES. mv_bind/mv_use/mv_move gain place forms taking the
// compound key - place_name's spelling ("p.b", "o.g.b"). Identifiers cannot
// contain '.', so the two namespaces cannot collide; the key is nsave'd only
// where an entry is actually CREATED (mv_bind stores the pointer, and the
// find-by-stack-buffer needs no save). Absence still means LIVE: only a split
// poisons, and untracked places (borrows, statics, arrays) answer silently.
//
// Law 4's hard rule, once more for the file: mvname[] is IMMUTABLE once
// inserted - no entry is renamed, deleted or compacted. The carry law binds
// the destination's key beside the source's tombstone; revival is a state
// write in place (mv_bind), never a removal: the snapshot/stash rows pair by
// INDEX and would misalign.
int mv_bind_place(char *key, int dep, int ln) {
  char m[64];
  int i;
  i = mv_find(key);
  if (i < 0 && mvn < 64) {
    i = mvn; mvn = mvn + 1;
    mvname[i] = nsave(key);            // the key outlives the caller's buffer
  }
  if (i < 0) {
    sprintf(m, "too many owned values in one function to track moves");
    kerr(ln, m);
    return -1;
  }
  mvstate[i] = LIVE;                   // a bind IS the revival: in place
  mvline[i] = 0;
  mvdep[i] = dep;
  mvrgen[i] = regchkn ? reggenv[regchkn - 1] : 0;   // F1/F5 columns well-formed
  mvblp[i] = chk_depth;                // (a place row is never a tether target)
  mvcbl[i] = ln;                       // phase 14: a place key is never a
  mvbflag[i] = 0;                      // borrow row - and a row reused under
  mvbteth[i] = 0;                      // a new key carries no stale borrow
  if (chk_top && !chk_ifn) mvbody[i] = 0;   // mv_bind's loop rule, same law
  return i;
}

// the use-after-move check of a place: the wording prints the KEY, so a
// split's poison says 'p.b' while a moved root at a field door still says
// 'p' (the root's mv_use at the NDot arm runs FIRST and keeps its line).
int mv_use_place(char *key, int ln) {
  char m[PLACESMAX + 128];      // law 5 (phase 28): the message spells the
                                // whole place key, capped at PLACESMAX
  int i;
  i = mv_find(key);
  if (i < 0 || mvstate[i] == LIVE) return 0;
  sprintf(m, "use of '%s' after it was moved (moved at line %d)", key, mvline[i]);
  return kerr(ln, m);
}

// silent for the consumer arms that follow a walk which already spoke (the
// flips re-read the door without stacking a second message)
int mv_dead(char *key) {
  int i;
  i = mv_find(key);
  return i >= 0 && mvstate[i] == MOVED;
}

// the poison of a place: create MOVED when absent (the door was live from
// absence and closes now), citing ln. root is the place's root NAME: its dep
// rides the entry (the rebind law judges the root's region, the same one the
// field's block lives in). chk_loop rides mv_move's rule: a split inside a
// loop body poisons at the loop exit unless a body-top re-bind revives it.
int mv_move_place(char *key, char *root, int ln) {
  int i;
  int dep;
  i = mv_find(key);
  if (i < 0) {
    dep = regchkn;
    if (root) {
      i = mv_find(root);
      if (i >= 0) dep = mvdep[i];      // a place entry copies the ROOT's dep
    }
    i = mv_bind_place(key, dep, ln);
    if (i < 0) return 0;
  }
  mvstate[i] = MOVED;
  if (mvline[i] == 0) mvline[i] = ln;
  if (chk_loop) mvbody[i] = 1;
  return 0;
}

// is key INSIDE the place spelled by place? A key equal to place is NOT
// inside it (only a strict "<place>." prefix rides), and since identifiers
// cannot contain '.', "pp.b" is not inside "p" and no prefix can over-hit.
int mv_prefixed(char *key, char *place) {
  int i;
  i = 0;
  while (place[i]) {
    if (key[i] != place[i]) return 0;
    i = i + 1;
  }
  return key[i] == '.';
}

// laws 4c/6, ONE scan shared by the travel refusals and the clone refusal:
// the first MOVED entry under place. Callers speak their own family's
// wording; key/ln answer the field and its line.
int mv_dead_field(char *place, char *key, int *ln) {
  int i;
  i = 0;
  while (i < mvn) {
    if (mvstate[i] == MOVED && mv_prefixed(mvname[i], place)) {
      if (key) strcpy(key, mvname[i]);
      if (ln) *ln = mvline[i];
      return 1;
    }
    i = i + 1;
  }
  return 0;
}

// law 4, the carry: a whole-struct move takes its DEAD field doors with it.
// The destination's prefixed entries are REVIVED in place first (its old
// block leaked per the documented model and its doors are moot), then every
// MOVED "src." entry is CARRIED BY COPY-BIND under the destination's key -
// state, line and dep and all - while the source entry stays MOVED as a
// PERMANENT TOMBSTONE (its door really is dead; L1 forbids the rename).
// Without the carry, `let z = p.b; let w = p; let y = w.b;` would read w.b
// fresh-live from absence and double-own the header z already holds. `ln` is
// the MOVING statement's line: the carried entry's own line rides from the
// source row below, but a full table speaks through mv_bind_place's kerr(ln),
// and a carry that overflows must cite the move, not kiln:0.
int mv_carry(char *src, char *dst, int ln) {
  char k[PLACESMAX + 128];   // law 5 (phase 28): the destination's name plus
  char *tail;                // the carried tail, never more than PLACESMAX
  int i;
  int j;
  i = 0;
  while (i < mvn) {                    // revive the destination's doors first
    if (mv_prefixed(mvname[i], dst)) { // (in place: never a removal)
      mvstate[i] = LIVE;
      mvline[i] = 0;
    }
    i = i + 1;
  }
  i = 0;
  while (i < mvn) {                    // carry the source's dead doors
    if (mv_prefixed(mvname[i], src) && mvstate[i] == MOVED) {
      tail = mvname[i] + strlen(src);
      if (strlen(dst) + strlen(tail) > PLACESMAX) continue;   // law 5: a door
      strcpy(k, dst);                      // whose carried key cannot be
      sprintf(k + strlen(k), "%s", tail);  // spelled whole is not carried -
      j = mv_bind_place(k, mvdep[i], ln);     // `let v = o;` as "v.g.b": the tail
      if (j >= 0) {                         // root's spelling, unchanged
        mvstate[j] = MOVED;                 // bind-then-move: bind is the one
        mvline[j] = mvline[i];              // writer that may create, and the
        mvdep[j] = mvdep[i];                // carried line cites the split
      }
    }
    i = i + 1;
  }
  return 0;
}

// law 4's revival half for a materialized place: a rebind-to-fresh-literal
// or whole-place literal store makes the block whole again, so every entry
// prefixed with it revives IN PLACE. Absence means LIVE, so only the dead
// doors are in the table; tombstones elsewhere stay (they key other blocks).
int mv_revive_prefix(char *place) {
  int i;
  i = 0;
  while (i < mvn) {
    if (mv_prefixed(mvname[i], place)) {
      mvstate[i] = LIVE;
      mvline[i] = 0;
    }
    i = i + 1;
  }
  return 0;
}

// the root NAME under a place (the key's first spelling, the rebind law's
// src mirror of `z = p;`)
char *mv_place_root(struct Node *nd) {
  struct Node *p;
  p = nd;
  while (p && p->kind != NVar) p = p->a;
  return p ? p->s : 0;
}



// SIM A: silent: this argument is a place whose ROOT is dead (moved row or
// closed region): the walk already spoke the death sentence at the root.
// SIM D adds the tether gate's silent question for BORROW rows (see below).
int mv_bgate_dead_s(char *nm) {
  struct Bth *t;
  int i;
  i = mv_find(nm);
  if (i < 0 || !mvbflag[i]) return 0;
  if (mvstate[i] == MOVED) return 1;
  if (mvblp[i] > chk_depth) return 1;
  t = (struct Bth *)mvbteth[i];
  while (t) { if (!bth_alive(t)) return 1; t = t->next; }
  return 0;
}

int place_root_dead_s(struct Node *a) {
  char *rk; struct Node *p; int i; char key[PLACESMAX + 128];   // law 5: place-sized
  if (!a) return 0;
  if (a->kind == NVar)
    return (a->sym && a->sym->name) ? mv_bgate_dead_s(a->sym->name) : 0;
  if (a->kind != NDot && a->kind != NIndex) return 0;
  place_name(key, a);                        // SIM A2: the place's own row
  i = mv_find(key);
  if (i >= 0 && mvstate[i] != LIVE) return 1;
  rk = mv_place_root(a);
  if (rk) { i = mv_find(rk);
            if (i >= 0 && mvbflag[i]) {
              if (mv_bgate_dead_s(rk)) return 1;
            } else if (i >= 0 && mvstate[i] != LIVE) return 1; }
  p = a; while (p && p->kind != NVar) p = p->a;
  if (p && p->sym && region_closed_s(p->sym)) return 1;
  return 0;
}

int nborrow_target_dead_s(struct Node *a2) {
  if (!a2) return 0;
  if (place_root_dead_s(a2->a)) return 1;
  if (a2->sym && mv_dead_plain_s(a2->sym)) return 1;
  if (a2->sym && a2->sym->name && mv_bgate_dead_s(a2->sym->name)) return 1;
  if (a2->sym && region_closed_s(a2->sym)) return 1;
  return 0;
}

// how a type reads in a mismatch message: "a Point", "a Buf", "an array", "a
// scalar". A name or parameter answers from its symbol; sdef says which struct.
// a struct-array symbol. Kind 11 doubles as KConst (kiln.h), so kind alone
// lies: isconst and not the kind is the KConst test, and the two kinds are
// mutually exclusive by where they live (a const is a static, an array of
// structs is a region binding).
int is_arr_struct(struct Sym *s) {
  return s && s->kind == KArrStruct && !s->isconst;
}

int sym_word(char *out, struct Sym *s) {
  struct SDef *d;
  if (s && (s->kind == KStruct || s->kind == KStructB)) {
    d = s->sdef;
    sprintf(out, "a %s", d->name);
    return 0;
  }
  if (s && (s->kind == KBuf || s->kind == KBufOwn)) { strcpy(out, "a Buf"); return 0; }
  if (s && (s->kind == KArrByte || s->kind == KArrInt)) { strcpy(out, "an array"); return 0; }
  if (is_arr_struct(s)) { strcpy(out, "an array"); return 0; }   // a struct array is
  strcpy(out, "a scalar");                                       // an array (Semantics 9)
  return 0;
}

// what an argument carries (a borrow answers with what it borrows: that is the
// value the parameter receives)
struct SDef *place_sdef(struct Node *nd);
int arg_word(char *out, struct Node *a2) {
  struct SDef *d;
  struct Sym *s;
  if (a2 && a2->kind == NStructNew) {
    d = def_find(a2->s);
    if (d) { sprintf(out, "a %s", d->name); return 0; }
  }
  if (a2 && a2->kind == NClone) {               // a clone answers with its
    s = 0;                                      // source's word
    if (a2->a && a2->a->kind == NVar) s = a2->a->sym;
    if (s) return sym_word(out, s);
  }
  if (a2 && (a2->kind == NVar || a2->kind == NBorrow) && a2->sym) return sym_word(out, a2->sym);
  if (a2 && a2->kind == NCall && borrow_call(a2) && borrow_call(a2)->retstruct) {
    sprintf(out, "a %s", borrow_call(a2)->retstruct->name);   // phase 14 R2: the
    return 0;                                    // -> &T result answers with its
  }                                              // struct (the S refusal names it
                                                 // honestly: "this is a G")
  if (a2 && is_buf_place(a2)) {                 // a place that holds a whole
    d = place_sdef(a2);                         // value answers with its type;
    if (d) { sprintf(out, "a %s", d->name); return 0; }   // a Buf field's word
    strcpy(out, "a Buf"); return 0;                       // is just a Buf, and
  }                                             // the wants family stays honest
  if (a2 && a2->kind == NStr) { strcpy(out, "a string"); return 0; }   // KStr's word:
  strcpy(out, "a scalar");                                             // the wants family
  return 0;                                                            // names literals too
}

int check_stmts(struct Node *l);
int is_struct_place(struct Node *nd);           // defined with the field helpers,
int place_as_scalar(struct Node *nd, struct Node *v, char *plain);   // read by the contracts
struct SDef *place_sdef(struct Node *nd);       // the two place readers the fit rules
int place_bytes(struct Node *nd);               // and the borrow arms share

// the pseudo-builtins (kiln-internal table numbers, outside sys.h's range) read the
// M position as a copy target: a live Buf name - static, let-bound or borrow param -
// is accepted there, the exact widening Task 4 of 4a built for B. The name pays for
// the write with its own cap, so no borrow form is wanted (or needed).
int m_is_copy_target(struct Node *a, char *nm) {
  if (builtin_num(nm) < 200) return 0;
  if (a && a->kind == NVar && a->s && mv_flavour_name(a->s) == 1)
    return 0;                // phase 14 law 5: a SHARED bound borrow is
  return a && a->kind == NVar && a->tk == KBuf;    // READ-ONLY - the copy target
}                                                // pays for the write with its
                                                 // block, a borrow has none to pay
                                                 // with. Phase 15 law 5: the MUT
                                                 // row takes the same mark a &mut
                                                 // param takes, so it reaches EVERY
                                                 // M pseudo-builtin slot (reserve
                                                 // AND the exec/args copy family);
                                                 // the contract loop gates the row.

// an array at a real syscall's M position: the fit rule (below) judges what it
// lends. stat is element-agnostic - its stat_t lands in an [int; N] just like a
// byte array - but the write still wants the &mut sigil, the uniform M discipline
// phases 2-4a set: & is read-only, a syscall that writes takes &mut.
int m_is_arr_borrow(struct Node *a) {
  if (!a || a->kind != NBorrow || !a->sym) return 0;
  return a->sym->kind == KArrByte || a->sym->kind == KArrInt
      || is_arr_struct(a->sym);     // a struct array lends its bytes like any other
}

// a &place borrow (Task 2): the chain the check pass resolved. Its TERMINAL
// field Sym carries the byte count the borrow lends - a field's size is already
// a byte number (Task 1's layout), so the fit rules read it directly. From
// Task 3 the terminal may also be a struct element, which lends one element.
int m_is_place_borrow(struct Node *a) {
  if (!a || a->kind != NBorrow || !a->a) return 0;
  if (is_buf_place(a->a)) return 0;   // &p.b (phase 10) is NOT the place-fit
  return place_bytes(a->a) != 0;      // family: the field's 4 words are never
}                                     // what travels - the borrow loads the
                                      // field word and lends the header's
                                      // bytes, so the RUNTIME dyn tail (the
                                      // header's live len) judges it, exactly
                                      // as a whole-name borrow's does

// the RETStruct or RETBuf fn a call node names, or 0 (phase 8 Task 2: the
// SUBJECT of the binding law, phase 9 law 6 widening the family to the returned
// Buf). Such a call materializes only where a binding can catch it —
// every other position refuses with the law's own wording, which one helper
// speaks so all the placement arms stay verbatim alike.
struct Fn *sret_call(struct Node *nd) {
  struct Fn *f;
  if (!nd || nd->kind != NCall || builtin_num(nd->s) >= 0) return 0;
  f = fn_find(nd->s);
  if (f && (f->ret == RETStruct || f->ret == RETBuf)) return f;
  return 0;
}
// the RETBorrow fn a call node names, or 0. BESIDE sret_call and deliberately
// not widening it: the binding law and the discards (law 8) judge the VALUE
// calls only - a returned borrow is no materialization that needs catching,
// and kilnown's `lent(&q);` discards must stay (phase 14). Today the contract
// loop's direct-result B/S accept is the one reader (law 6).
struct Fn *borrow_call(struct Node *nd) {
  struct Fn *f;
  if (!nd || nd->kind != NCall || builtin_num(nd->s) >= 0) return 0;
  f = fn_find(nd->s);
  if (f && f->ret == RETBorrow) return f;
  return 0;
}
// the value kind a bound sret call names: RETBuf gives a KBuf name (the literal-
// bound Buf's check-side shape: len/index/push/borrow/clone/move all see KBuf),
// RETStruct its struct.
int sret_kind(struct Fn *g) { return g->ret == RETBuf ? KBuf : KStruct; }
int bind_first(struct Node *nd) {
  return kerr(nd->line, "bind the result first");
}
static int check_ret_struct(struct Node *nd, struct Fn *f);   // below, after
static int check_ret_buf(struct Node *nd, struct Fn *f);      // the return-law
                                                              // helpers it calls

// one call: a builtin's argument count comes from the table, a fn of this file's from
// its parameter list. A builtin's contract characters then judge each argument:
// S a string literal or a live Buf name (the path a program computed), B a string
// literal, a borrow or a live Buf name, M a &mut borrow, i (or none) any scalar
// but never a bare string literal (the i positions below judge it).
// The arguments are checked first: their kinds are what the contracts read.
int check_call(struct Node *nd) {
  struct Fn *f;
  char m[PLACESMAX + NAMEMAX + 128];  // law 5 (phase 28): the worst message
                                      // here spells a name AND a place
  int want; int have; int i; int c; int save;
  int mbor;                              // 1: an M door already spoke about a
                                         // bound borrow name (phase 14 law 5)
  struct Node *arg; struct Node *a2; struct Sym *p; struct Sym *bs;
  struct SDef *d;
  char w1[2 * NAMEMAX + 128];           // law 5: mv_borrow_gate's two-name
  char w2[NAMEMAX + 16]; int ok; int lim; int slf;   // sentence lands in w1
  int ov; int need; int hit;          // the shared fit tail below (phase 19): the
                                      // count that overshoots and the target size
                                      // it misses; hit is a DEDICATED flag, set
                                      // only when a violation fires - no value
                                      // guard (a 0-byte borrow must still speak)
  char w1p[PLACESMAX + 128];            // the phase 10 lend-law wording: the place
  char fk[PLACESMAX + 128]; int fl;     // law 6's travel guard: the dead door
  struct Node *rn; struct Sym *rs;    // under a place, and its root
  arg = nd->a;                                  // the bind-first law at the argument
  while (arg) {                                 // position, every callee (the spec's
    if (sret_call(arg->a))                      // f(mk()); a materialization wants
      return bind_first(arg->a);                // a binding to catch it, and no
    arg = arg->b;                               // argument list is one
  }
  have = arg_count(nd->a);
  want = builtin_nargs(nd->s);
  if (want >= 0) {
    if (builtin_num(nd->s) >= 200 && builtin_num(nd->s) < 202)
      needsargs = 1;          // argc/arg named: main's preamble saves the two words
                              // (pool is 202: it names neither, and pays for nothing)
    if (builtin_var(nd->s))
      nd->val = 1;            // an exec site: check's mark, lit_walk's cue - the
                              // call gets its own table area in .Ldata (emit.c)
    if (have != want && !(builtin_var(nd->s) && have > want && have <= builtin_vmax(nd->s))) {
      // a variadic builtin takes its fixed minimum up to its maximum: only
      // outside that band is the count itself the error, and the message says so
      if (builtin_var(nd->s)) {
        sprintf(m, "'%s' takes %d to %d arguments, this call gives %d",
                nd->s, want, builtin_vmax(nd->s), have);
        return kerr(nd->line, m);
      }
      sprintf(m, "'%s' takes %d argument(s), this call gives %d", nd->s, want, have);
      return kerr(nd->line, m);
    }
    save = chk_arg;                              // a borrow is a value only directly
    slf = chk_litfresh;                          // in a call's argument list (and
    chk_arg = 1; chk_litfresh = 0;               // the binding law's fresh-build
    check_stmts(nd->a);                          // flag does not cross into an
    chk_litfresh = slf; chk_arg = save;          // argument's literal words)
    i = 0;                                       // the contracts, with kinds known
    arg = nd->a;
    while (arg) {
      c = builtin_contract(nd->s, i);
      if ((c == 'B' || c == 'S' || c == 'M') && arg->a && arg->a->kind == NVar
          && arg->a->sym)
        arg->a->sym->esc = 1;          // phase 23 Task 2: a marked name stands at
                                       // a lend/bytes contract - its slot joins
                                       // the refused set (the channel's belt:
                                       // such names are compound anyway)
      mbor = 0;                          // phase 14 laws 3+5: a bound borrow
      if ((c == 'B' || c == 'S' || c == 'M') && arg->a && arg->a->kind == NVar
          && arg->a->sym && !mv_borrowed(arg->a->sym)) {   // phase 16 law 2: a
        if (region_closed_s(arg->a->sym)) {   // PLAIN name at a B/S/M slot is
          mbor = 1;                    // a USE too, and the chk_arg walk
        } else if (mv_use(arg->a, arg->a->sym)) {   // skips it. Death order
          mbor = 1;                    // is REGION, then MOVE (law 3a): the
        }                              // walk's region_open already SPOKE a
                                       // region death at this use, so that
                                       // arm says nothing here (asking the
                                       // move question over it would speak
                                       // twice on every after-close shape).
                                       // A row dead in life gets mv_use's
                                       // one move sentence right here, be-
                                       // fore any form or flavour test be-
                                       // low (law 3), and law 4 lands free:
                                       // the whole argument walk is done, so
                                       // a move inside THIS statement al-
                                       // ready moved the row. Both arms
                                       // carry mbor (the M doors' own test
                                       // at the bottom of this round skips
                                       // the dead row); the S/B form tests
                                       // ride mv_dead_plain_s, law 3's teeth.
      }
      if (arg->a && arg->a->kind == NVar && arg->a->sym
          && mv_borrowed(arg->a->sym)) { // NAME at a contract position is a
        if (c == 'M') {                  // USE the chk_arg walk skips it. The
          if (region_closed_s(arg->a->sym)) {  // REGION dies FIRST (fix 2, law
            mbor = 1;                    // 6: the door asks the name doors' own
          } else if (mv_borrow_gate(arg->a->s, nd->line, w1)) {  // question, in
            kerr(nd->line, w1);          // their own order) and the walk has
            mbor = 1;                    // already printed that sentence: a
          } else if (mv_flavour(arg->a->sym) == 1) {      // region-dead row is
            sprintf(m, "argument %d of '%s': M wants a &mut borrow: a returned "   // kill leaves the
                     "borrow is read-only", i + 1, nd->s);   // row DEAD and
            kerr(nd->line, m);           // answering flavour 1 (the merge
            arg->val = 1;                // restore hands mvjb's 1 back as
            mbor = 1;                    // the row's flavour), so testing
          }                              // flavour first told a dead name it
        } else if (c == 'B' || c == 'S') {   // was READ-ONLY. The gate answers
          if (!region_closed_s(arg->a->sym)  // REGION dies FIRST here too (fix 2,
              && mv_borrow_gate(arg->a->s, nd->line, w1))   // law 6): the walk's
            kerr(nd->line, w1);              // region_open already spoke that
        }                                // death at this same use, and a dead
                                         // row answers death alone. An open
                                         // region keeps the gate's pinned
                                         // sentences (move, join, loop, lend
                                         // region) for a live row untouched.
      } else if (c == 'M' && arg->a      // the mark (m_is_copy_target) and
          && mv_place_root(arg->a) && is_buf_place(arg->a)   // stands at the
          && mv_flavour_name(mv_place_root(arg->a))) {   // bare M door like a
        if (mv_borrow_gate(mv_place_root(arg->a), nd->line, w1)) {  // &mut
          kerr(nd->line, w1);            // param - and the PLACE twin keeps
          mbor = 1;                      // the same order (law 6: the death
        } else if (mv_flavour_name(mv_place_root(arg->a)) == 1) {   // gate
          sprintf(m, "argument %d of '%s': M wants a &mut borrow: a returned "   // before any
                     "borrow is read-only", i + 1, nd->s);     // flavour test).
          kerr(nd->line, m);             // The B/S arm rides the SAME gate
          mbor = 1;                      // (F4): a dead tether, a join kill
        }                                // or an outer use of a loop-body
      }                                  // bind all refuse here (law 3's
                                         // measured hole: the contract loop
                                         // is the use-check for a DIRECT
                                         // argument name. The hole for PLAIN
                                         // names CLOSED in phase 16 (law 2):
                                         // the gate above runs mv_use for them,
                                         // borrow rows keep this arm.
      // the S position READS bytes: the accepted pair is the literal/Buf-name
      // lend family - a literal gives its .Ldata bytes, a name its block word at
      // call time ([hdr, #8]), the same shape an exec table slot bakes. A Buf
      // name's bytes are read by the kernel as a C string: the BYTES carry the
      // terminator - arg stops before it, the caller pushes 0. A sigil form
      // gives nothing here: S wants the name, and it only READS.
      if (c == 'S' && arg->a && arg->a->kind == NVar && arg->a->tk == KBuf)
        arg->val = 1;                    // the mark emit_args materialises: the
                                         // block pointer, not the header
      if (c == 'S' && arg->a && borrow_call(arg->a) && !borrow_call(arg->a)->retstruct)
        arg->val = 1;                    // phase 14 law 6, R2: the S ACCEPT is the
                                         // BUF flavour only - S reads BYTES, and a
                                         // -> &T result's bytes are a struct, not
                                         // a string (measured: stat() through a
                                         // borrowed G read a garbage path). One
                                         // shot still, the escape law covers the
                                         // referent, emit_args reads the word
      if ((c == 'S' || c == 'B') && is_buf_place(arg->a) && !place_root_dead_s(arg->a)) {
        place_name(w1p, arg->a);              // a bare p.b at a contract position
        sprintf(m, "a field lends through a borrow: &%s", w1p);   // lends nothing
        kerr(nd->line, m);                    // sound (phase 10): the marked-name
      } else if (c == 'S' && arg->a && arg->a->kind != NStr &&
          !(arg->a->kind == NVar && arg->a->tk == KBuf) &&
          !(borrow_call(arg->a) && !borrow_call(arg->a)->retstruct) &&
          !mv_dead_plain_s(arg->a->sym) && !place_root_dead_s(arg->a)) {   // SIM A
                                         // row answered death at the gate
                                         // above, not form; a LIVE wrong-
                                         // type row keeps this exact
                                         // sentence.
                                         // (R2: the STRUCT flavour is no longer
                                         // excluded here - it meets this honest
                                         // sentence, arg_word naming its struct)
        arg_word(w1, arg->a);
        sprintf(m, "argument %d of '%s': S contract wants a string or a Buf, "
                   "this is %s", i + 1, nd->s, w1);
        kerr(nd->line, m);
      }
      if (c == 'B' && arg->a && arg->a->kind == NVar && arg->a->tk == KBuf)
        arg->val = 1;                    // a live Buf name at a B position lends
                                         // its bytes and live len (the prelude's
                                         // print passes its own & parameter; the
                                         // mutation of read's M keeps its sigil)
      if (c == 'B' && arg->a && borrow_call(arg->a))
        arg->val = (arg->b && !borrow_call(arg->a)->retstruct) ? 2 : 1;
                                         // phase 14 law 6 (the door the ex-
                                         // err_bufamp_contract pin carried since
                                         // phase 10): a direct -> & result stands
                                         // at B - a one-shot lend, so accept and
                                         // mark; the emit_args arm and the word
                                         // fix (law 7) are this accept's other
                                         // halves: together they print the BYTES.
                                         // R1: a COUNT beside a BUF result marks
                                         // 2 - the slot keeps the HEADER so the
                                         // fit tail can bound the count by the
                                         // live len (the door must not be the
                                         // only unguarded bytes-reader); every
                                         // other marked call keeps the plain 1
      if (c == 'B' && arg->a && arg->a->tk != KStr && arg->a->tk != KRef &&
          arg->a->tk != KRefMut && !(arg->a->kind == NVar && arg->a->tk == KBuf)
          && !is_buf_place(arg->a) && !borrow_call(arg->a)
          && !mv_dead_plain_s(arg->a->sym) && !place_root_dead_s(arg->a)) {  // SIM A
                                          // sentence the gate above spoke
                                          // stands ALONE at a dead plain
                                          // row (a moved STRUCT at write
                                          // meets death, not this flavour)
                                          // (the Buf field
                                         // answered the lend law above; the direct
                                         // borrow result is the accept above)
        sprintf(m, "argument %d of '%s': B contract wants a string or a borrow", i + 1, nd->s);
        kerr(nd->line, m);
      }
      if (c == 'M' && arg->a && m_is_copy_target(arg->a, nd->s))
        arg->val = 1;                // a live Buf name at a pseudo-builtin's M position
                                     // is the copy target: the mark is check's answer
                                     // and emit's cue (the 4a mark shape for B)
      if (c == 'M' && !mbor && arg->a && arg->a->kind == NBorrow   // review-fix
          && !arg->a->a && arg->a->sym && mv_borrowed(arg->a->sym) // F3: the open
          && arg->a->tk != KRefMut                                // M door for a
          && (arg->a->sym->kind == KBuf                           // bound borrow
              || arg->a->sym->kind == KBufOwn)) {                 // - the NBorrow
        if (mv_borrow_gate(arg->a->s, nd->line, w1)    // law 6's corollary, ONE
            || region_closed_s(arg->a->sym)) {         // MISTAKE SPEAKS ONCE (phase
          arg->val = 1;                // 15 step 0, COMPLETED by fix 2): a DEAD row
          mbor = 1;                    // speaks death ALONE, and the door's
        } else {                       // liveness question is the NAME DOORS'
          if (mv_flavour(arg->a->sym) == 2) {   // question - region open AND the
            sprintf(m, "argument %d of '%s': M wants a &mut borrow: &%s is a "   // a
                       "read-only lend", i + 1, nd->s, arg->a->s);   // MUT row is
          } else {                                   // honest: the row IS
            sprintf(m, "argument %d of '%s': M wants a &mut borrow: a returned "   // writable,
                       "borrow is read-only", i + 1, nd->s);         // the LEND
          }                                                       // is not; the
          kerr(nd->line, m);                                     // gate question
          arg->val = 1;                                            // (the very
          mbor = 1;                                                // one mv_use
        }                                // asked before refusing) is answered and
                                       // DISCARDED here, AND SO IS THE REGION
                                       // QUESTION (fix 2): a region-dead row met
                                       // `this name's region is closed` from the
                                       // walk, and calling a row the REGION had
                                       // released a READ-ONLY lend was untrue
                                       // twice - the row was writable, and its
                                       // problem was death. The rights wording
                                       // stays a LIVE row's problem and only its own
                                       // shared lend (w4b: the lender's len
                                       // grew to 10 where 3 bytes lived). The
                                       // &place form meets the place door
                                       // above, the &mut form is the mint
                                       // door's (one mistake speaks once);
                                       // the struct flavour keeps the
                                       // plain M contract sentence (pinned).
      }
      if (c == 'M' && builtin_num(nd->s) == 203 && arg->a
          && arg->a->kind == NBorrow && arg->a->sym
          && !(arg->a->a && is_buf_place(arg->a->a))
          && (arg->a->sym->kind == KBuf || arg->a->sym->kind == KBufOwn))
        arg->val = 1;                // reserve's M position is the MOVABLE Buf, so the
                                     // &mut sigil is honest: the builtin rewrites the
                                     // very header the borrow names (len, cap, block).
                                     // The bare name the family already reads stays
                                     // accepted (m_is_copy_target above).
      if (c == 'M' && builtin_num(nd->s) == 203 && arg->a
          && is_buf_place(arg->a))
        arg->val = 1;                // reserve p.b, n (phase 10): the MOVABLE Buf
                                     // also answers through its place - the word
                                     // rewritten is the header the field carries,
                                     // and the header ADDRESS never moves (only
                                     // its block does), so the field word rides
                                     // untouched. Other builtins' M positions and
                                     // the exec/arg slots stay name-keyed: a bare
                                     // p.b lends nothing anywhere else.
      if (c == 'M' && arg->a && !mbor && !place_root_dead_s(arg->a)) {   // SIM A
        if (builtin_num(nd->s) >= 200) {
          if (!arg->val) {           // for a pseudo-builtin the marked name above is
            sprintf(m, "argument %d of '%s': the M contract wants a live Buf name"
                       " (the copy goes into its block)", i + 1, nd->s);
            kerr(nd->line, m);       // the only acceptance: a literal, a string, an
          }                          // array or a &mut borrow all answer here too
        } else if (arg->a->tk != KRefMut) {
          sprintf(m, "argument %d of '%s': M contract wants &mut", i + 1, nd->s);
          kerr(nd->line, m);
        }
      }
      if (c == 'M' && builtin_num(nd->s) < 200
          && arg->a && arg->a->kind == NBorrow && arg->a->sym) {
        bs = arg->a->sym;
        if (bs->kind == KBuf || bs->kind == KBufOwn) {
          sprintf(m, "argument %d of '%s': a Buf is not a read target: the M contract wants"
                     " a &mut array (a Buf keeps its own length)", i + 1, nd->s);
          kerr(nd->line, m);      // read cannot grow or re-length a Buf: the bytes it
        }                         // took would stay unreachable behind len == 0
      }
      ov = 0; need = 0; hit = 0;      // every argument starts clean: whichever
                                      // fit arm finds a violation sets the pair
                                      // and raises hit; the print below reads it
      if (c == 'M' && builtin_num(nd->s) < 200 && !arg->b
          && arg->a && (m_is_arr_borrow(arg->a) || m_is_place_borrow(arg->a))) {
        // the M position is the last argument: no count rides the stack, so the
        // syscall's write is fixed - stat and, since phase 19, readdir: the
        // kernel writes its stat_t (3 ints) or its dirent_t (a char name[64]
        // plus three ints, 76 bytes; sys.h). an array that lends fewer bytes
        // fails here, at compile time, where read's counted fit trap cannot reach.
        // A &place borrow joins the rule lending the PLACE's bytes (fix round):
        // the kernel cannot write stat_t into a field that owns fewer than 12.
        bs = arg->a->sym;
        lim = place_bytes(arg->a->a);           // &place: the terminal's bytes (a
        if (!lim) {                             // field's size, or one element's)
          if (arg->a->a && arg->a->a->kind == NDot && arg->a->a->sym)
            bs = arg->a->a->sym;                // &place: the terminal field
          lim = bs->size;
          if (bs->kind == KArrInt) lim = lim * 4;    // the same lend as emit's check
          if (is_arr_struct(bs)) lim = bs->size * bs->sdef->size;   // elements x bytes
        }
        if (builtin_num(nd->s) == 43) {         // readdir: the fixed write is a
          if (lim < 76) { ov = lim; need = 76; hit = 1; }   // dirent_t, 76 bytes -
        }                                       // it rides the shared print
        else if (lim < 12) {                    // below, one sentence for both
                                                // fit shapes; stat keeps its own
          sprintf(m, "argument %d of '%s': %d bytes does not fit the 12 byte target",
                  i + 1, nd->s, lim);
          kerr(nd->line, m);
        }
      }
      if ((c == 'B' || c == 'M') && builtin_num(nd->s) < 200 && arg->b
          && arg->a && m_is_place_borrow(arg->a)) {
        // a &place borrow at a counted position meets a LITERAL count in the
        // compile (fix round): the borrow lends the PLACE's bytes - the terminal
        // field Sym's size - and an overshoot is a bug the compiler can see.
        // Whole-name borrows keep today's runtime fit trap exactly as the oob
        // cases pin it, and a COMPUTED count on a place rides that same tail,
        // sized by the place's terminal field or element (emit's lend check).
        lim = place_bytes(arg->a->a);       // the terminal's bytes: a field's size,
                                            // or one element's (Task 3)
        if (arg->b->a && arg->b->a->kind == NInt && arg->b->a->val > lim) {
          ov = arg->b->a->val; need = lim; hit = 1;   // the count rides the print
        }
      }
      if (hit != 0) {                         // the shared fit print: the counted
        sprintf(m, "argument %d of '%s': %d bytes does not fit the %d byte target",
                i + 1, nd->s, ov, need);      // arm above and readdir fixed-write
        kerr(nd->line, m);                    // arm both reach it through ov/need
      }
      if (c != 'S' && c != 'B' && c != 'M' && arg->a && arg->a->kind == NStr) {
        sprintf(m, "argument %d of '%s': the i contract wants an int, "
                   "this is a string", i + 1, nd->s);
        kerr(nd->line, m);              // a bare literal reads like putchar('x')
      }                                 // in C but hands the word-reading i
                                        // position text: every i of every
                                        // builtin refuses it (S and B want it)
      if (c != 'S' && c != 'B' && c != 'M' && is_struct_place(arg->a)) {
        sprintf(m, "argument %d of '%s': this is a struct, take a field of it", i + 1, nd->s);
        kerr(nd->line, m);              // a place of struct type (phase 7 Semantics 3):
      }                                 // the i position reads a word, and the path
                                        // says where the word lives
      if (c != 'S' && c != 'B' && c != 'M' && is_compound_value(arg->a)
          && !is_arr_name(arg->a)) {     // the i contract reads the word: a
        sprintf(m, "argument %d of '%s': this parameter wants a scalar", i + 1, nd->s);
        kerr(nd->line, m);                  // compound name is a value, not a
      }                                     // scalar (an array named itself at
                                            // the NVar arm, and the fn's own
                                            // scalar parameters judge theirs too)
      i = i + 1;
      arg = arg->b;
    }
    return 0;
  }
  f = fn_find(nd->s);
  if (!f) {
    sprintf(m, "no such function %s", nd->s);
    return kerr(nd->line, m);
  }
  want = sym_count(f->params);
  if (have != want) {
    sprintf(m, "'%s' takes %d argument(s), this call gives %d", nd->s, want, have);
    return kerr(nd->line, m);
  }
  save = chk_arg;                                // the arguments first: their kinds are
  slf = chk_litfresh;                            // what the parameters judge (the
  chk_arg = 1; chk_litfresh = 0;                 // fresh-build flag stays out)
  check_stmts(nd->a);
  chk_litfresh = slf; chk_arg = save;
  arg = nd->a;
  p = f->params;
  i = 0;
  while (arg) {
    a2 = arg->a;
    if (is_ref_param(p)) {                        // the parameter borrows: a Buf or a
      if (!a2 || a2->kind != NBorrow) {           // struct (Task 1's KStructB)
        if (a2 && a2->kind == NStr) {             // a bare literal lends its bytes and
          if (p->ismut) {                         // length at a plain &: it has no
            kerr(nd->line, "cannot mutably borrow a string literal");   // owner to grant
          } else if (p->kind == KStructB) {       // writes, and no name to mv_use
            sym_word(w2, p);                      // (a literal lives at depth 0: no
            arg_word(w1, a2);                     // region_open to consult either). A
            sprintf(m, "argument %d of '%s': wants %s, this is %s", i + 1, nd->s, w2, w1);   // struct
            kerr(nd->line, m);                    // borrow reads no header: wants
          } else {                                // family, like every mismatch
            arg->val = 1;                         // emit: lend a header over the
          }                                       // literal's bytes (litarg)
        } else if ((!is_compound_name(a2) || (p->kind == KBuf && !p->ismut
                    && a2->sym && a2->sym->kind == KBuf && a2->sym->isstatic))
                   && !place_root_dead_s(a2)) {   // SIM H1: a bare STATIC Buf name
                                                  // pushes word 0, never the header:
                                                  // the door is the ampersand
          sprintf(m, "argument %d of '%s': this parameter borrows, pass & or &mut",
                  i + 1, nd->s);                  // moves) the caller's name, but
          kerr(nd->line, m);                      // mutation asks for the sigil
        } else if (p->ismut && !place_root_dead_s(a2)) {   // SIM D                    // too: a bare name must not
          sprintf(m, "argument %d of '%s': this parameter is &mut, pass &mut",
                  i + 1, nd->s);                  // mint &mut access it never
          kerr(nd->line, m);                      // took
        } else if (a2->sym) {                     // a bare name reads, and it
          if (mv_dead_field(a2->s, fk, &fl)) {    // must be of the borrowed
            sprintf(m, "'%s' cannot travel: field '%s' was moved (line %d)",   // kind: a struct
                    a2->s, fk, fl);               // whose doors are dead is not
            kerr(nd->line, m);                    // one whole value any more,
          } else if (!mv_use(nd, a2->sym)) {      // not even to a read-only
            ok = 1;                               // parameter (law 6: the hole
            if (p->kind == KBuf                   // would travel with it)
                && a2->sym->kind != KBuf && a2->sym->kind != KBufOwn) ok = 0;   // a struct base is no
            if (p->kind == KStructB               // header, and an array's
                && !(a2->sym->sdef == p->sdef     // length cannot
                     && (a2->sym->kind == KStruct // travel: reading one as
                         || a2->sym->kind == KStructB))) ok = 0;   // the other silently
            if (!ok) {                            // aliases
              sym_word(w1, a2->sym);
              sym_word(w2, p);
              sprintf(m, "argument %d of '%s': wants %s, this is %s", i + 1, nd->s, w2, w1);
              kerr(nd->line, m);
            }
          }
        }
      } else if (p->ismut && a2->tk != KRefMut   // &mut only (the M contract's rule)
                 && !nborrow_target_dead_s(a2)) {  // SIM D
        sprintf(m, "argument %d of '%s': this parameter is &mut, pass &mut",
                i + 1, nd->s);
        kerr(nd->line, m);
      } else if (p->kind == KStructB) {           // a struct borrow: the target is
        bs = a2->sym;                             // that struct, owned or re-borrowed
        d = place_sdef(a2->a);                    // (&place, Task 2-3: the field or
        if (d) {                                  // the element the path ends on is
          ok = d == p->sdef;                      // the target - its type answers, and
          sprintf(w1, "a %s", d->name);           // the word names IT: &a[i] lends an
        } else {                                  // element, not the array, and the
          if (a2->a && (a2->a->kind == NDot      // root's own word would be wrong
                      || a2->a->kind == NIndex))  // (its base rides, no header at all)
            bs = a2->a->sym;
          ok = 0;
          if (bs) ok = (bs->kind == KStruct || bs->kind == KStructB)
                    && bs->sdef == p->sdef;
          sym_word(w1, bs);
        }
        if ((d || bs) && !ok && !nborrow_target_dead_s(a2)) {   // SIM D
          sym_word(w2, p);
          sprintf(m, "argument %d of '%s': wants %s, this is %s", i + 1, nd->s, w2, w1);
          kerr(nd->line, m);
        }
        if ((d || bs) && ok && !d && bs && !a2->a
            && mv_dead_field(bs->name, fk, &fl)) {   // &p at a struct borrow with
          sprintf(m, "'%s' cannot travel: field '%s' was moved (line %d)",   // a dead door
                  bs->name, fk, fl);                 // under it: law 6 grounds
          kerr(nd->line, m);                         // the whole value either way
        }
      } else if (a2->sym && !is_buf_place(a2->a)
          && a2->sym->kind != KBuf && a2->sym->kind != KBufOwn
          && !nborrow_target_dead_s(a2)) {   // SIM D
        sprintf(m, "argument %d of '%s': a borrowing parameter borrows a Buf (an array's"
                   " length cannot travel yet)", i + 1, nd->s);   // Buf: its header
        kerr(nd->line, m);                                        // carries the length
      } else {
        a2->off = 1;                              // lend the header, not the bytes
      }                                           // (a KBuf-field borrow reaches
                                                  // the header through its field
                                                  // word: same object, deeper door)
    } else if (p && (p->kind == KStruct || p->kind == KBufOwn)) {
      ok = 0;                                     // an owned parameter takes a
      if (a2 && a2->kind == NBorrow) {            // value: the matching anonymous
        sprintf(m, "argument %d of '%s': this parameter is a value, a borrow does not fit",
                i + 1, nd->s);                    // literal, or a name this call
        kerr(nd->line, m);                        // moves in
      } else if (a2 && a2->kind == NStructNew && p->kind == KStruct
                 && def_find(a2->s) == p->sdef) {
        ok = 1;
      } else if (a2 && a2->kind == NVar && a2->sym && !is_arr_name(a2)) {
        bs = a2->sym;                             // a bare name at an owned param
        if (bs->isstatic) {                       // is its last use: a move, and
          sprintf(m, "cannot move '%s': static values do not move", a2->s);
          kerr(nd->line, m);                      // only the caller's own value
        } else if (is_ref_param(bs)) {            // can travel (a moved source
          sprintf(m, "cannot move '%s': a borrow does not move", a2->s);  // was
          kerr(nd->line, m);                      // named by the argument walk,
        } else if (p->kind == KBufOwn             // and an array by its own)
                   && bs->kind != KBuf && bs->kind != KBufOwn) {
          sym_word(w2, p);
          sym_word(w1, bs);
          sprintf(m, "argument %d of '%s': wants %s, this is %s", i + 1, nd->s, w2, w1);
          kerr(nd->line, m);
        } else if (p->kind == KStruct
                   && !(bs->kind == KStruct && bs->sdef == p->sdef)) {
          sym_word(w2, p);
          sym_word(w1, bs);
          sprintf(m, "argument %d of '%s': wants %s, this is %s", i + 1, nd->s, w2, w1);
          kerr(nd->line, m);
        } else if (mv_dead_field(a2->s, fk, &fl)) {   // law 6: a struct with a dead
          sprintf(m, "'%s' cannot travel: field '%s' was moved (line %d)",   // field door is no
                  a2->s, fk, fl);                     // longer whole - it cannot
          kerr(nd->line, m);                          // travel into a value
        } else if (!mv_use(nd, bs)) {                 // parameter: the move would
          ok = 1;                                     // mint a second owner of
          mv_move(bs, nd->line);                      // what the split already
        }                                             // took out. The argument
                                                      // walk named this name
                                                      // live; the door speaks here
      } else if (a2 && a2->kind == NClone) {    // a clone at an owned parameter:
        bs = 0;                                   // the fresh copy moves in,
        if (a2->a && a2->a->kind == NVar) bs = a2->a->sym;   // the source stays live
        if (p->kind == KBufOwn                    // (the argument walk already
            && bs && (bs->kind == KBuf || bs->kind == KBufOwn)) ok = 1;   // judged the
        else if (p->kind == KStruct && bs         // operand: live, owned, and
                 && bs->kind == KStruct && bs->sdef == p->sdef) ok = 1;   // in this region
        else if (p->kind == KBufOwn && a2->a      // clone p.b in r at a Buf field:
                 && a2->a->kind == NDot && a2->a->field   // the walk (the NClone arm)
                 && is_buf_place(a2->a)) ok = 1;  // judged the place - live doors
      } else if (is_buf_place(a2)                 // f(p.b), phase 11 law 2: a
                 && p->kind == KBufOwn) {         // field moves OUT - the split
        rn = a2;                                  // the checker now allows. The
        while (rn && rn->kind != NVar) rn = rn->a;   // root answers the static and
        rs = rn ? rn->sym : 0;                    // borrow laws; a dead door was
        if (rs && rs->isstatic) {                 // spoken by the walk (once-
          sprintf(m, "cannot move '%s': static values do not move", rn->s);   // ness: the
          kerr(nd->line, m);                      // flip re-reads it silently)
        } else if (rs && is_ref_param(rs)) {      // and a borrowed struct never
          split_field(nd->line);                  // shares a field: law 8's
        } else {                                  // split wording still speaks
          place_name(w1p, a2);
          if (!mv_dead(w1p))
            mv_move_place(w1p, rs ? rs->name : 0, nd->line);   // poison the door
          ok = 1;                                 // citing THIS line
        }
      }
      if (!ok && a2 && a2->kind != NBorrow && !is_compound_name(a2)) {
        if (is_struct_place(a2)) {              // a place does not travel by value
          sprintf(m, "argument %d of '%s': this is a struct, take a field of it",
                  i + 1, nd->s);                // (Task 2's borrow of a place is the
          kerr(nd->line, m);                    // way to hand one on)
        } else {
          sym_word(w2, p);
          arg_word(w1, a2);
          sprintf(m, "argument %d of '%s': wants %s, this is %s", i + 1, nd->s, w2, w1);
          kerr(nd->line, m);
        }
      }
    } else if (a2 && a2->kind == NBorrow) {       // a plain parameter takes a value
      sprintf(m, "argument %d of '%s': this parameter is a value, a borrow does not fit",
              i + 1, nd->s);
      kerr(nd->line, m);
    } else if (a2 && a2->tk != KScalar) {
      if (a2->tk == KStr) {                       // a literal at a scalar parameter:
        sym_word(w2, p);                          // the wants family names both sides
        arg_word(w1, a2);                         // (a compound's word is its own
        sprintf(m, "argument %d of '%s': wants %s, this is %s", i + 1, nd->s, w2, w1);   // message
        kerr(nd->line, m);                        // with a name on one side: here
      } else if (is_struct_place(a2)) {           // a place of struct type: Semantics
        sprintf(m, "argument %d of '%s': this is a struct, take a field of it",   // 3:
                i + 1, nd->s);                    // a scalar parameter reads a word
        kerr(nd->line, m);
      } else {
        sprintf(m, "argument %d of '%s': this parameter wants a scalar", i + 1, nd->s);
        kerr(nd->line, m);
      }
    }
    p = p->next;
    i = i + 1;
    arg = arg->b;
  }
  return 0;
}

// what an expression is (a K* kind) and how deep it lives (0: the program region).
// These are the answers the safety rules read; check_expr computes them once per node
// into nd->tk/nd->td, and emit and later rules read the fields rather than recompute.
int expr_kind(struct Node *nd) {
  struct Node *p;
  if (!nd) return KScalar;
  if (nd->kind == NStr) return KStr;
  if (nd->kind == NBorrow) return nd->val ? KRefMut : KRef;
  if (nd->kind == NArrNew) {                      // an array literal: the element's
    if (nd->s2) return KArrStruct;                // byte size rode val, its type
    return nd->val == 1 ? KArrByte : KArrInt;     // name rides s2 (Semantics 5)
  }
  if (nd->kind == NStructNew) return KStruct;
  if (nd->kind == NCall && sret_call(nd))      // a -> Point call is a VALUE (the
    return sret_kind(sret_call(nd));           // binding law judges where it may
                                               // sit; every kind reader below sees
                                               // a struct, never a fake scalar)
  if (nd->kind == NCall && borrow_call(nd))    // phase 14 law 1 (the kind stamp):
    return borrow_call(nd)->retstruct ? KStruct : KBuf;   // a -> & result names a
                                               // READ-ONLY value of the borrowed
                                               // type - the scalar doors (arithmetic,
                                               // the if test, wants-a-scalar, the
                                               // int stores, return as int) all
                                               // speak their EXISTING sentences
                                               // through this stamp (measured blast
                                               // radius, re-verified by the pins)
  if (nd->kind == NIndex) {                     // an element of a struct array is a
    p = nd->a;                                  // place OF that struct (Semantics 6):
    while (p && p->kind == NIndex) p = p->a;    // the arm proved the array (a chain
    if (p && p->kind == NVar && is_arr_struct(p->sym))   // may sit over an element:
        return KStruct;                         // the root is still the array)
  }
  if (nd->kind == NDot && nd->sym && nd->sym->kind == KStruct)
    return KStruct;                             // a path ending in a nested field is
                                                // a place of that struct's type (the
                                                // check stamped the field Sym)
  if (nd->kind == NDot && nd->sym && nd->sym->kind == KBuf)
    return KBuf;                                // phase 10: a path ending in a Buf
                                                // field is the Buf's word (the header
                                                // address). Without this stamp every
                                                // scalar consumer reads p.b as an int
                                                // - a SILENT leak of the header word
                                                // (let x = p.b; would compile); with
                                                // it the split refusals and the
                                                // wants/scalar/contract families see
                                                // a Buf. Only buf fields (phase 10
                                                // grammar) can answer here, so no
                                                // pre-phase program shifts.
  if (nd->kind == NClone && nd->a && nd->a->kind == NVar && nd->a->sym)
    return nd->a->sym->kind;                    // a clone is its source's kind
  if (nd->kind == NVar && nd->sym) return nd->sym->kind;
  return KScalar;
}

int expr_depth(struct Node *nd) {
  if (!nd) return 0;
  if (nd->kind == NVar && nd->sym) return nd->sym->depth;   // a static lives at 0
  if (nd->kind == NBorrow && nd->sym) return nd->sym->depth;
  if (nd->kind == NArrNew && nd->sym) return nd->sym->depth;  // its region's mark cell
  if (nd->kind == NStructNew && nd->sym) return nd->sym->depth;
  return 0;
}

// what a bare compound name is: with moves live it names a value on the move,
// not a refusal - the let, the compound assignment and the owned parameter
// decide what happens to it. An array name is the exception: it never moves,
// and the NVar arm says so once; the parents stay quiet about that child, so
// one mistake is one message (that is what is_arr_name is for).
int is_compound_name(struct Node *nd) {
  struct Sym *s;
  if (!nd || nd->kind != NVar) return 0;
  s = nd->sym;
  if (!s) return 0;
  return s->kind == KBuf || s->kind == KBufOwn || s->kind == KStruct
      || s->kind == KArrByte || s->kind == KArrInt || is_arr_struct(s);
}

// a compound expression at a scalar return: the struct family names the type
// that does not fit the declared word (phase 8 law 2: "cannot return this as
// int"); the Buf and plain-array families keep the full listing the arm has
// always read. ret tells which scalar the fn declared (RETUnit reads as int).
int ret_compound(int ln, int tk, int ret) {
  if (tk == KStruct || tk == KStructB || tk == KArrStruct) {
    if (ret == RETByte) return kerr(ln, "cannot return this as byte");
    return kerr(ln, "cannot return this as int");
  }
  return kerr(ln, "cannot return a Buf, struct or array: return a scalar or a"
                  " borrow");
}

// any compound VALUE: a name, an anonymous struct literal or a clone. The
// scalar positions (a builtin's i contract) read this: a literal or a clone
// pushed as an int argument is the same mistake as a bare name, and only
// the owned-parameter paths are the compound positions a value can fit.
int is_compound_value(struct Node *nd) {
  if (!nd) return 0;
  if (nd->kind == NCall && borrow_call(nd)) return 1;   // phase 14 L2: the stamped
                                                        // -> & result is a compound
                                                        // value at a builtin i too
                                                        // (the rule reads THIS, not
                                                        // the kind - without the
                                                        // clause the post-stamp i
                                                        // positions would launder
                                                        // the word); sret and len
                                                        // positions answer as before
  return is_compound_name(nd) || nd->kind == NStructNew || nd->kind == NClone;
}

// a bare array name: the one compound name the NVar arm still refuses (the
// permanent message), so every parent suppresses its own complaint about it
int is_arr_name(struct Node *nd) {
  struct Sym *s;
  if (!nd || nd->kind != NVar) return 0;
  s = nd->sym;
  if (!s) return 0;
  return s->kind == KArrByte || s->kind == KArrInt || is_arr_struct(s);
}

// a parameter that borrows (kind KBuf or KStructB, set by the parser for & and &mut),
// or a name the borrowing law holds (phase 14): a bound borrow name may not
// move, clone, re-lend its slot or split its target - the same walls a &
// parameter lives behind, so it answers is_ref_param too. (Name-keyed via the
// mv row rather than a Sym bit per the L5 ruling: rows are re-resolved, Sym
// slots are reused; the flag says the CURRENT binding is a borrow.)
int is_ref_param(struct Sym *s) {
  if (s && s->isparam && (s->kind == KBuf || s->kind == KStructB)) return 1;
  return mv_borrowed(s);
}

// a compound name lives in a region: it is usable only while that region is open.
// Past the closing brace its arena is released, so reading or lending it there is
// use-after-free - the depth rule that makes "escape is nesting depth" true.
// A bound borrow name with a NON-EMPTY tether set is exempt (phase 14 R3):
// its lifetime IS the tether - the target's own region rule and the tether
// walk speak for it (a borrow of a static or a &-parameter lives beyond any
// region). A borrow name with no tether - the {static} marker of a by-value
// callee is not a tether - keeps the ordinary rule: it was born in a region
// and dies with it. THE EXEMPTION IS NOT FOR EVERY TETHERED ROW (fix 2): a
// region-guarded row - an owned-parameter callee's result - is judged by its
// region DESPITE its tethers, because law 3 makes the block that moved in a
// legal referent and the row cannot outlive the region that owns it. BOTH laws
// then apply and the row dies at the EARLIER death: this rule refuses it after
// the close, and the tether gate below the close still refuses it after a move.
int region_open(struct Node *nd, struct Sym *s) {
  if (!region_closed_s(s)) return 0;
  return kerr(nd->line, "this name's region is closed: move the use inside it");
}

// the field's position in its struct (the store arm and the arity rules read the
// position; the byte offset lives on the field Sym). -1: not a field.
int field_index(struct SDef *d, char *nm) {
  struct Sym *s; int i;
  i = 0;
  s = d->fields;
  while (s) { if (!strcmp(s->name, nm)) return i; s = s->next; i = i + 1; }
  return -1;
}

// the field's Sym at a position: the same walk's other answer - it carries the
// byte offset (off), the field's bytes (size) and, for a nested field, its kind
// and sdef. The caller proved the index, so the walk always lands.
struct Sym *field_at(struct SDef *d, int i) {
  struct Sym *s;
  s = d->fields;
  while (s && i > 0) { s = s->next; i = i - 1; }
  return s;
}

// the struct a place's type, when the place IS a struct: the field's struct for
// a path into one, the element's for an index of a struct array (Semantics 6:
// the element is a place of the array's element type). 0: not a struct place -
// the scalar refusals speak for it.
struct SDef *place_sdef(struct Node *nd) {
  struct Node *p;
  if (!nd) return 0;
  if (nd->kind == NDot) {
    if (nd->sym && nd->sym->kind == KStruct) return nd->sym->sdef;   // the check
    return 0;                                    // stamped the terminal field Sym
  }
  if (nd->kind == NIndex) {
    p = nd->a;                                   // the NIndex arm proved this array
    while (p && p->kind == NIndex) p = p->a;     // (a chain may sit over an element:
    if (p && p->kind == NVar && is_arr_struct(p->sym)) return p->sym->sdef;   // the
  }                                              // root is still the array itself)
  return 0;
}

// the place as its writer spelled it: the root, then each step in reading
// order (o, o.q, o.i.x, a[]). The borrow-return mismatch names the PLACE
// (Task 3): `return &o.q` said only `&o` while blaming a Q.
// Law 5 (phase 28): the spelling CAPS at PLACESMAX bytes. A chain of long
// names can spell more than any message buffer holds, so a part that does
// not fit is dropped: the message still names the front of the place, and
// every buffer that receives a place is sized to PLACESMAX + its text.
void place_name(char *out, struct Node *nd) {
  int n;
  if (!nd) { strcpy(out, ""); return; }
  if (nd->kind == NDot) {
    place_name(out, nd->a);
    n = strlen(out);
    if (n + 1 + strlen(nd->s) <= PLACESMAX) sprintf(out + n, ".%s", nd->s);
    return;
  }
  if (nd->kind == NIndex) {
    place_name(out, nd->a);
    n = strlen(out);
    if (n + 2 <= PLACESMAX) sprintf(out + n, "[]");
    return;
  }
  strcpy(out, nd->s ? nd->s : "?");
}

// the bytes a place owns: what a borrow of it lends (the length law follows the
// terminal Sym). A field's own size; an element's byte size. 0: not a place.
int place_bytes(struct Node *nd) {
  struct SDef *d;
  d = place_sdef(nd);
  if (!d) return 0;
  if (nd->kind == NIndex) return d->size;        // one element
  return nd->sym->size;                          // the field's bytes (Task 1's
}                                                // layout: already a byte number)

// a path that ends in a nested field (or, from Task 3, a struct element): a
// PLACE of struct type. It is not a value: it lives inside its root's bytes, and
// every scalar consumer refuses it with Semantics 3's words.
int is_struct_place(struct Node *nd) {
  if (!nd) return 0;
  return place_sdef(nd) != 0;
}

// the message a scalar consumer answers a struct place with; plain is the
// consumer's own wording for the compounds it already refused (their messages
// keep their exact text)
int place_as_scalar(struct Node *nd, struct Node *v, char *plain) {
  if (is_struct_place(v))
    return kerr(nd->line, "this is a struct, take a field of it");
  return kerr(nd->line, plain);
}

// a place whose terminal Sym is a KBuf field (phase 10): p.b. The walk's NDot
// arm stamps the terminal field Sym, so this reads only after check_expr has
// been over the path. It is the key of the split law - the struct owns the
// field word, so the field never travels apart from the struct: the refusals
// at a let's source, an owned-parameter argument, a -> buf return, a clone and
// a field store all speak ONE wording through split_field, and &p.b plus the
// emitter read the same key.
int is_buf_place(struct Node *nd) {
  if (!nd) return 0;
  return nd->kind == NDot && nd->sym && nd->sym->kind == KBuf;
}

int split_field(int ln) {
  return kerr(ln, "a struct owns its Buf fields - the struct moves, not the field");
}

// law 2's fill refusal for an owning literal field.
int own_field_want(int ln) {
  return kerr(ln, "this field owns a Buf - its word is a fresh call or a"
                  " moved Buf name");
}

// filling an OWNING field (phase 10 law 2). Two shapes are legal: a `-> buf`
// call - the phase-9 sret hands the field the header address - and ONLY at
// the two chk_litfresh materializations (the fresh let build and the literal
// return: a store position has no call arm, by law not by accident), and a
// bare LIVE owned Buf name - the name MOVES into the block and mv_move's
// poison cites the literal's line; the moved-name shape fills the fresh sites
// AND the whole-name rebind / whole-place store, one shape for all of them.
// Everything else - a scalar, a string, a borrow, a struct name, a name of
// the wrong kind, a moved-from name - lands in the field's one message. And
// one mistake speaks once: an inner walk that already spoke (the arity of a
// call, a name whose region closed) silences this arm.
int check_owning_field(struct Node *nd, struct Node *e) {
  struct Fn *g;
  struct Sym *s;
  int i;
  int nb;
  if (e && e->kind == NVar && e->sym) {         // the name shape is adjudicated
    s = e->sym;                                 // here, not by the NVar arm: a
    if (region_open(nd, s)) return 1;           // moved-from name is the field
    if (s->isstatic || is_ref_param(s))         // law's case, not a use-after-
      return own_field_want(nd->line);          // move (a borrow or a static
    if (s->kind == KBuf || s->kind == KBufOwn) {  // never moves in)
      i = mv_find(s->name);
      if (i < 0 || mvstate[i] == LIVE) {        // live: the word rides the block,
        mv_move(s, nd->line);                   // and the poison cites THIS line
        return 0;
      }
      return own_field_want(nd->line);          // moved-from: the law speaks
    }
    return own_field_want(nd->line);            // a name of the wrong kind
  }
  if (e && e->kind == NBorrow)                  // a lend is not a word: the
    return own_field_want(nd->line);            // field wants an owner
  nb = nerr;
  check_expr(e);                                // walk the inside (a call's args,
  if (nerr != nb) return 0;                     // a literal's fields): what spoke
  g = e ? sret_call(e) : 0;                     // there, spoke once
  if (g && g->ret == RETBuf && chk_litfresh)    // a fresh build takes the `-> buf`
    return 0;                                   // call's header as the field word
  return own_field_want(nd->line);              // a struct call at an owning
}                                               // field, a buf call at a store,
                                                // arithmetic: that one message

// a struct literal against its declaration: the def, the field count, and every
// field expression a scalar (or a name the move rule already spoke about). The
// def comes back for the let's symbol; 0 when there is nothing to bind. The
// expression arm and the NLet region block share this.
struct SDef *check_struct_lit(struct Node *nd) {
  char m[NAMEMAX + 128]; struct SDef *d; struct SDef *fd;
  struct Node *c; struct Sym *fs; int n; int spoken; struct Fn *g2;
  d = def_find(nd->s);
  if (!d) { sprintf(m, "no such struct %s", nd->s); kerr(nd->line, m); return 0; }
  n = arg_count(nd->a);
  if (n != d->nfields) {
    sprintf(m, "struct '%s' takes %d field(s), this literal gives %d", nd->s, d->nfields, n);
    kerr(nd->line, m);
  }
  chk_arg = 0;
  c = nd->a;
  fs = d->fields;
  while (c) {
    if (fs && fs->kind == KBuf) {         // an OWNING field (phase 10 law 2):
      check_owning_field(nd, c->a);       // fresh call or moved name, else once
    } else {
      check_expr(c->a);
      if (fs && fs->kind == KStruct) {        // a nested field wants a BARE literal of
        fd = 0;                               // exactly its struct (Semantics 10): the
        spoken = 0;                           // NStructNew arm's check_expr has already
        if (c->a && c->a->kind == NStructNew) // walked its arity and fields - here the
          fd = def_find(c->a->s);             // if (Task 2 joins the family): a FRESH
        else if (c->a && sret_call(c->a)) {   // build may take a struct call as the
          g2 = sret_call(c->a);               // field's word - the call copies its
          if (g2->ret == RETBuf) {            // value into the field's slot, the
                                              // element rule at the call's shape.
            /* chk_litfresh hole fixed (phase 10): keyed on the RETURN kind -
               a `-> buf` call fills no struct field's slot. No bind_first,
               no fd: the field-kind wording below speaks it ONCE. */
          } else if (chk_litfresh) {
            fd = g2->retstruct;               // RETStruct fills fd as ever
          } else {                            // a struct call at a store position
            bind_first(c->a);                 // is the binding law's own case: bind-
            spoken = 1;                       // first is what it says, ONCE - the
          }                                   // field-kind arm stays silent
        }
        if (!spoken && (!fd || fd != fs->sdef)) {   // Anywhere else the binding law
          sprintf(m, "a struct field wants a value of type '%s'", fs->sdef->name);
          kerr(nd->line, m);                  // refuses it before the walk gets here
        }
      } else if (c->a && c->a->tk != KScalar && !is_arr_name(c->a))
        kerr(nd->line, "struct field wants an int");   // a bare buf or struct name
    }                                         // is a value, not an int (and from
                                              // phase 10 a Buf field's path too:
                                              // expr_kind stamps it KBuf)
    c = c->b;
    if (fs) fs = fs->next;
  }
  return d;
}

// the 'in' region rule shared by every position that builds a fresh compound:
// the name must be the innermost open one, and the region's mark cell rides the
// literal (the bump and the escape rules read it there). The NLet arm and a
// struct rebind (an assignment's fresh-literal RHS) call it; the deeper rebind
// rule below judges where the rebind itself may sit (a let's fresh name is
// born at the current depth, so only the rebind caller has something to check).
int lit_in_region(struct Node *nd, struct Node *lit) {
  char m[NAMEMAX + 128]; char *rn; struct Sym *s; int i;
  rn = (lit->kind == NStructNew || lit->kind == NCall || lit->kind == NStr)
       ? lit->s2 : lit->s;              // a struct call's in-form (Task 2) keeps
                                        // the region name in s2 too
  if (!rn) {
    if (lit->kind == NStructNew) return kerr(nd->line, "a struct wants 'in' with a region");
    return kerr(nd->line, "an array wants 'in' with a region");
  }
  i = -1;                                    // the name must be the innermost open one
  if (regchkn) {
    s = regchk[regchkn - 1];
    if (!strcmp(s->name, rn)) i = regchkn - 1;
  }
  if (i < 0) { sprintf(m, "'%s' is not the innermost region here", rn);
               return kerr(nd->line, m); }
  lit->sym = regchk[i];
  return 0;
}

// The rebind region rule: a compound assignment (a fresh literal or a bare
// name) lands its block in the target's slot, and that block must outlive the
// name. Both the target and a bare-name source must therefore have been bound
// in the region the statement is written in: a deeper binding's block dies at
// that region's pop while the name lives on dangling, and a shallower source
// would carry its block inward against the region rule's grain. A param
// (binding depth 0) rebinds at the function body's top level, its region.
// The two sides answer apart: a target bound elsewhere says the name outlives
// the block it would take; a SOURCE bound elsewhere says what is actually
// misplaced - the statement, not the name. A name the table does not hold
// has no dep to judge (mv_bind refuses the overflow, so it only stands
// where a binding already failed to be tracked).
int rebind_region(struct Node *nd, struct Sym *s, struct Sym *src) {
  char m[3 * NAMEMAX + 128];
  int i;
  i = mv_find(s->name);
  if (i < 0) return 0;
  if (mvdep[i] != regchkn) {
    sprintf(m, "'%s' does not live long enough: rebind it in its own region", s->name);
    return kerr(nd->line, m);
  }
  if (src) {
    i = mv_find(src->name);
    if (i >= 0 && mvdep[i] != regchkn) {
      sprintf(m, "'%s' cannot be assigned here: rebind '%s' in the region where '%s' lives",
              src->name, s->name, src->name);
      return kerr(nd->line, m);
    }
  }
  return 0;
}

// Does this arm's statement list provably not reach the join: its LAST top-
// level statement exits, or ends in an if whose every arm exits - both arms
// when there is an else, and never without one: that if's skip path reaches
// the join. A return mid-arm followed by more statements still contributes
// its end state: walking every path through the arm is the explosion this
// rule exists to avoid, and the extra poisoning only ever costs a
// legal-looking program its compile.
int arm_exits(struct Node *l) {
  struct Node *last;
  last = 0;
  while (l) { last = l->a; l = l->b; }
  if (!last) return 0;
  if (last->kind == NRet || last->kind == NBreak || last->kind == NCont) return 1;
  if (last->kind == NIf)
    return last->c && arm_exits(last->b) && arm_exits(last->c);
  return 0;
}

// The branch: each arm is checked against its own copy of the entry table
// (the condition was checked against the entry state before the snapshot).
// At the join an entry is moved iff moved on ANY arm that reaches the join -
// an all-paths join would accept exactly the double use this checker exists
// to reject: the arm that moved would read the moved name below the if. An
// arm that provably exits reaches no join and contributes nothing; without
// an else the skip path contributes the entry state, which the restored
// table already holds. A joined entry cites the first arm that moved it.
int chk_if(struct Node *nd) {
  int te; int ee; int cp; int i; int j; int moved; int ln; int sv; int si;
  int lev; int jn; int over; int b; int br;
  br = chk_ifn;                        // stable while nested arms reuse mvsp
  if (!mv_push(nd->line)) return 0;    // past the rows the error names itself
  te = arm_exits(nd->b);
  ee = 0;
  if (nd->c) ee = arm_exits(nd->c);
  sv = chk_top;
  si = chk_ifn;
  chk_top = 0;                         // an arm's re-own does not revive the
  chk_ifn = chk_ifn + 1;               // name on every path: no loop clears
  check_stmts(nd->b);
  mv_stash();
  mv_pop();                            // the entry state back, mvn TRUNCATED
  b = br * 64;                         // this branch's then-arm stash row
  lev = mvnlev[mvsp];                  // to the arm level: what the then arm
                                       // bore joins from the stash by NAME
  check_stmts(nd->c);                  // no else: rests at the entry state
  chk_top = sv;
  chk_ifn = si;
  i = 0;
  while (i < lev) {                    // entries below the arm level keep the
    moved = 0;                         // index-join UNCHANGED: names are
    ln = 0;                            // immutable, so the pairing is always
    if (!te && mvsave[b + i]) { moved = 1; ln = mvlsave[b + i]; }
    cp = 1;
    if (nd->c && ee) cp = 0;           // the else arm's end state contributes
    if (cp && mvstate[i]) {            // unless it exits; with no else this
      moved = 1;                       // is the skip path: the entry state
      if (!ln || mvline[i] < ln) ln = mvline[i];
    }
    if (mvbflag[i] || mvbsave[b + i]) {    // phase 14 law 4 (review-fix F4): the
      if (moved) {                     // entry-level borrow row rides the
        mvstate[i] = MOVED;            // ordinary moved-union - a borrow row
        mvline[i] = ln;                // moves only when a NESTED join killed
      } else {                         // it inside an arm. The old tether
        mvstate[i] = LIVE;             // EQUALITY there was dead law: a
        mvline[i] = 0;                 // borrow name is never rebound or
      }                                // shadowed inside an arm (both doors
      if (mvbflag[i] != 2 && mvbflag[i] != 4)   // an untouched MUT row (2, or
        mvbflag[i] = (mvbflag[i] >= 3 || mvbsave[b + i] >= 3) ? 3 : 1;   // guarded 4)
                                       // keeps its flavour across the join (the
                                       // revert-it proof: with the guard gone it
                                       // reads back shared and refuses a live
                                       // write), and the downgrade to shared
                                       // keeps the REGION GUARD bit: a row that
                                       // dropped it here would be exempted by its
                                       // own tethers below and re-open the
                                       // after-close write (law 3, fix 2). The
                                       // KILL below still forces 1: that row is
                                       // MOVED, so the gate - never a flavour
                                       // test - is what answers for it.
      i = i + 1;                       // entry tether list and equality
                                       // folded to "not moved on either arm".
    } else {                           // folded to "not moved on either arm"
      if (moved) {
        mvstate[i] = MOVED;
        mvline[i] = ln;                // the first mover cites itself: the
      } else {                         // smaller of the two arms' lines
        mvstate[i] = LIVE;
        mvline[i] = 0;
      }
      i = i + 1;
    }
  }
  // Law 4b, the arm-borne entries: merged BY NAME over the stashed rows.
  // A key found on both sides joins MOVED-on-ANY with the earliest line; a
  // key from one side only joins with that side's state - a name BOUND AND
  // MOVED in one arm stays dead after the if (today's name behavior, kept).
  // The merged set is re-appended once; an entry the exiting arm bore
  // contributes nothing, exactly as an exiting arm moves nothing.
  jn = 0;
  over = 0;
  cp = 1;
  if (nd->c && ee) cp = 0;
  i = lev;
  if (cp) {                            // the else arm's bore rides the live
    while (i < mvn) {                  // table rows (its keys are in place)
      mvjname[jn] = mvname[i];
      mvjst[jn] = mvstate[i];
      mvjln[jn] = mvline[i];
      mvjdep[jn] = mvdep[i];
      mvjb[jn] = mvbflag[i];           // phase 14: the borrow rows ride the
      mvjbt[jn] = mvbteth[i];          // merge rows too. The kill for a borrow
      mvjcl[jn] = mvcbl[i];            // borne by ONE arm alone rides the
      if (mvjb[jn] && !mvjst[jn] && !te) {  // review-fix F4, the ABSOLUTE kill
        mvjst[jn] = MOVED;             // (the law of the old post-merge sweep
        mvjln[jn] = nd->line;          // now at build time): a borrow the else
      }                                // arm bound dies at the join however
      jn = jn + 1;                     // clean it looks - the then path never
                                       // ran the binding. An EXITING then arm
                                       // (te) reaches no join: spared, as in
                                       // the sweep it replaces
      i = i + 1;
    }
  }
  i = lev;
  if (!te) {
    while (i < mvnstash[br]) {
      j = 0;
      while (j < jn && strcmp(mvjname[j], mvnsave[b + i])) j = j + 1;
      if (j < jn && (mvbsave[b + i] || mvjb[j])) {  // review-fix F4: law 4 is
        mvjst[j] = MOVED;              // ABSOLUTE - a borrow key standing on
        mvjln[j] = nd->line;           // either side dies at the merge, SAME
        mvjb[j] = 1;                   // tethers included (the both-arms bind
        mvjbt[j] = mvbtsave[b + i];        // rides the join SLOT mechanism, broken
        mvjcl[j] = mvclsave[b + i];        // for ANY bound name: same-tether
      } else if (j < jn) {             // survival deferred with join-slot
        if (mvsave[b + i] || mvjst[j]) {   // unification). Both sides: MOVED-on-
          if (mvsave[b + i] && mvjst[j]) { // ANY, earliest line; LIVE only when
                                       // neither side moved
            if (mvlsave[b + i] && mvjln[j])
              mvjln[j] = (mvlsave[b + i] < mvjln[j]) ? mvlsave[b + i] : mvjln[j];
            else if (mvlsave[b + i]) mvjln[j] = mvlsave[b + i];
            mvjst[j] = MOVED;
          } else if (mvsave[b + i]) { mvjst[j] = MOVED; mvjln[j] = mvlsave[b + i]; }
          else mvjln[j] = mvjln[j];    // the else side moved: its row rides
        } else {
          mvjst[j] = LIVE;
          mvjln[j] = 0;
        }
      } else if (jn < 64) {            // the then side alone: its state and
        mvjname[jn] = mvnsave[b + i];      // its line, and its dep (the region
        mvjst[jn] = mvsave[b + i];         // it was bound in) - a borrow borne
        mvjln[jn] = mvlsave[b + i];        // by one arm alone joins dead
        mvjdep[jn] = mvdsave[b + i];
        mvjb[jn] = mvbsave[b + i];
        mvjbt[jn] = mvbtsave[b + i];
        mvjcl[jn] = mvclsave[b + i];
        if (mvbsave[b + i]) {
          mvjst[jn] = MOVED;
          mvjln[jn] = nd->line;
        }
        jn = jn + 1;
      } else over = 1;
      i = i + 1;
    }
  }
  mvn = lev;                           // re-append the merged set once (the
  i = 0;                               // keys are the same arena strings:
  while (i < jn) {                     // revival by absence below the arm
    if (mvn < 64) {                    // level is untouched, and no live row
      mvname[mvn] = mvjname[i];        // is renamed or removed - L1)
      mvstate[mvn] = mvjst[i];
      mvline[mvn] = mvjln[i];
      mvdep[mvn] = mvjdep[i];
      mvbflag[mvn] = mvjb[i];
      mvbteth[mvn] = mvjbt[i];
      mvcbl[mvn] = mvjcl[i];
      if (mvstate[mvn] == LIVE) mvline[mvn] = 0;
      mvn = mvn + 1;
    }
    i = i + 1;
  }
  if (over || lev + jn > 64)
    kerr(nd->line, "too many owned values in one function to track moves");
  return 0;
}

// the safety walk: names, arity and contracts (check_call), the borrow position rule
// (a borrow is a value only directly in a call's argument list), what may be stored
// and returned (scalars: an array or a borrow has no move in v1), and the in-region
// of an array. Every path that is not an argument list clears chk_arg first, so a
// borrow can only reach a check_expr that was entered as one.
// the parse binds a bare name with stat_find, which only sees statics registered
// so far: a file-scope static declared below its use reads as no name there. The
// rejection stands (a static is declare-before-use, like C) but the message says
// what to move. Writes the caller's m, answers 1 when nm names such a late static;
// consts keep their own second look in check_expr1.
int late_static(char *nm, char *m) {
  struct Sym *s;
  s = stat_find(nm);
  if (!s || s->kind == KConst) return 0;
  sprintf(m, "'%s' is declared later in the file - move it above this use", nm);
  return 1;
}

int check_expr1(struct Node *nd) {
  char m[PLACESMAX + 2 * NAMEMAX + 256];   // law 5 (phase 28): the worst
  char w1[NAMEMAX + 16]; char w2[NAMEMAX + 16];   // message here spells a place
  char w3[PLACESMAX + 128];         // AND two words ("return &place: wants X,
  char pk[PLACESMAX + 128];         // this is Y"). The place buffers - w3, the
  char fk[PLACESMAX + 128];         // law 1 key and the travel guard's field -
  char *rk;                           // a place's root spelling
  int fl;                             // the guard's dead-field line
  struct Node *rp;                    // a place's root node / root Sym (laws
  struct Sym *rs;                     // 2-4: the flips read the ROOT)
  struct Sym *s;
  struct Sym *src;
  struct Sym *fs;
  struct Node *s2;
  struct Node *s3;
  struct SDef *d;
  struct Fn *f;
  char *rn;
  int i;
  int ok;
  int sv;
  int sl;
  int slf;                        // the fresh-literal flag's save
  struct Fn *g;                   // a struct call's callee (the binding law)
  int sp;
  int eb;
  int re;
  int nb;                         // error count at this loop body's first
                                  // walk: a body that reported skips the
                                  // re-entry walk (per-body, per frame:
                                  // recursion keeps the enclosing loop's)
  if (!nd) return 0;
  // a bare compound name is a use: moved is the error, and an array name never
  // moves. A direct call argument (chk_arg) is the parameter loop's to judge
  // instead, so a name moved twice by one call is still one message per use.
  if (nd->kind == NVar) {
    if (!nd->sym) {                             // a const defined on a later line read
      s = stat_find(nd->s);                     // as no name when parse got here: only
      if (s && s->kind == KConst) nd->sym = s;  // consts get this second look; a static
    }                                           // below its use is reported next.
    if (!nd->sym && late_static(nd->s, m)) return kerr(nd->line, m);
    if (!nd->sym) { sprintf(m, "no such name '%s'", nd->s); return kerr(nd->line, m); }
    if (nd->sym->kind == KConst && nd->sym->isconst) {   // the fold: the use becomes
      if (nd->sym->line > nd->line) {           // the const's literal, so no name
        sprintf(m, "'%s' is not defined before this const", nd->s);   // reaches the
        return kerr(nd->line, m);               // moves or emit below. isconst and
      }                                         // not the kind alone: 11 doubles
                                                // as KArrStruct (kiln.h): a struct
      nd->kind = NInt;                          // array's name never folds. In
      nd->val = nd->sym->val;                   // place: nd->line is already the
      return 0;                                 // use's line, and the int keeps no name
    }
    if (region_open(nd, nd->sym)) return 1;
    if (!chk_arg && mv_use(nd, nd->sym)) return 1;
    if (nd->sym->kind == KArrByte || nd->sym->kind == KArrInt || is_arr_struct(nd->sym)) {
      sprintf(m, "arrays cannot be moved or assigned: use clone '%s' in r; to copy,"  // arrays never
              " or &%s to borrow", nd->s, nd->s);     // travel: the wording is permanent
      return kerr(nd->line, m);                 // (Semantics 9: a struct array is an
    }                                           // array, so it answers the same way)
    return 0;      // a live owned name passes: it is on the move, and the let,
  }                // the compound assignment or the owned parameter applies it
  if (nd->kind == NBorrow) {
    if (!chk_arg) return kerr(nd->line, "borrow wants a call argument");
    if (!nd->sym && late_static(nd->s, m)) return kerr(nd->line, m);
    if (!nd->sym) { sprintf(m, "no such name '%s'", nd->s); return kerr(nd->line, m); }
    nd->sym->esc = 1;                // phase 23 Task 2: &name takes the root's
                                     // address (and &place walks from it): the
                                     // root's slot is never a channel candidate
    if (region_open(nd, nd->sym)) return 1;
    if (mv_use(nd, nd->sym)) return 1;      // a borrow reads the name too (it
    if (nd->sym->kind != KArrByte && nd->sym->kind != KArrInt && nd->sym->kind != KBuf
        && nd->sym->kind != KBufOwn && nd->sym->kind != KStruct
        && nd->sym->kind != KStructB && !is_arr_struct(nd->sym))
      return kerr(nd->line, "borrow wants an array or a struct");
    if (nd->a) {                              // &place (&o.i, &a[i]): the chain
      if (check_expr(nd->a)) return 1;        // resolves as a read (the root's
      if (!place_sdef(nd->a) && !is_buf_place(nd->a))   // region and use ran above).
        return kerr(nd->line, "borrow wants an array or a struct");   // Only a struct
                                                       // place is borrowable - a
      // phase 10 law 4: a Buf field's place lends too (&p.b is a lend of the
      // header, not a split: the struct keeps owning the word). The check-side
      // state chosen for Task 1: this arm ACCEPTS it, and the emitter refuses
      // the KBuf-terminal borrow with its stub until the next task.
    }
    if (nd->val == 1 && is_ref_param(nd->sym) && !nd->sym->ismut
        && mv_flavour(nd->sym) != 2)
      // &mut stays with the owner: only a read-only BORROW parameter may not
      // mint it (an owned parameter owns its bytes outright). Phase 15 law 5:
      // the MUT bound row mints it too - this is the door that refuses today's
      // shared reserve(&mut c, n) (is_ref_param includes mv_borrowed), so it is
      // the door flavour 2 walks through and flavour 1 keeps refusing.
      return kerr(nd->line, "cannot mint &mut from a &: this name is borrowed read-only");
    return 0;
  }
  if (nd->kind == NStructNew) { check_struct_lit(nd); return 0; }
  if (nd->kind == NClone) {                   // clone x in r: the only copy. The
    if (nd->a && nd->a->kind == NDot) {       // operand is a USE, never a move:
      if (check_expr(nd->a)) return 1;        // parse keeps it a name or a path.
      if (is_buf_place(nd->a))                // Phase 11 law 5: clone p.b is a
        return lit_in_region(nd, nd);         // DEEP copy of one Buf - the walk's
    }                                         // hook judged the door LIVE (clone
    if (!nd->a || nd->a->kind != NVar)        // is a USE: the field STAYS live),
      return kerr(nd->line, "clone wants a buf, struct or array name");   // parse
    s = nd->a->sym;                           // keeps its bytes and stays live
    if (!s && late_static(nd->a->s, m)) return kerr(nd->line, m);
    if (!s) { sprintf(m, "no such name '%s'", nd->a->s); return kerr(nd->line, m); }
    if (region_open(nd, s)) return 1;
    if (s->kind != KBuf && s->kind != KBufOwn && s->kind != KStruct
        && s->kind != KStructB && s->kind != KArrByte && s->kind != KArrInt
        && !is_arr_struct(s))                 // a struct array clones at its element
      return kerr(nd->line, "clone wants a buf, struct or array name");   // width (Task 3)
    if (is_arr_struct(s)                      // Phase 11 law 6: an OWNING struct
        && s->sdef && def_owns(s->sdef))      // clones DEEP now (the struct arm's
      return kerr(nd->line,                   // fresh block, a fresh header + block
        "no clone of a struct that owns Bufs - move it");   // per owning field - but
    if (is_ref_param(s) || s->isstatic)       // an ARRAY of them keeps the phase-10
      return kerr(nd->line, "clone wants an owned value");   // refusal (five other
    i = mv_find(s->name);                     // guards read def_owns; only this
    if (i >= 0 && mvstate[i] != LIVE) {       // clone arm flipped)
      sprintf(m, "clone wants a live value: '%s' was moved (line %d)", s->name, mvline[i]);
      return kerr(nd->line, m);
    }
    place_name(pk, nd->a);                    // laws 4c/6, the one scan: a DEAD
    if (mv_dead_field(pk, fk, &fl)) {         // field door kills the clone. The
      sprintf(m, "clone wants a live value: '%s' was moved (line %d)",   // key IS the
              fk, fl);                        // printed name: the stale word still
      return kerr(nd->line, m);               // points at z's block - copying it
    }                                         // would mint the alias clone must
    return lit_in_region(nd, nd);             // never create (law 6's argument)
  }
  if (nd->kind == NDot) {                 // p.x, r.inner.x, and a[i].x: a field of a
    if (!nd->a || (nd->a->kind != NVar && nd->a->kind != NDot && nd->a->kind != NIndex))
      return kerr(nd->line, "cannot take a field of this");   // name, of another field
    if (nd->a->kind == NDot) {            // access, or of an element (the NIndex
      if (check_expr(nd->a)) return 1;    // arm's rule: no check_expr tripwire for
      fs = nd->a->sym;                    // the NAME base - the inner NDot arm of a
      if (!fs || fs->kind != KStruct)     // chain is the tripwire-free way to the
        return kerr(nd->line, "cannot take a field of this");   // root: region and
      d = fs->sdef;                       // mv_use ran there. Past it, the base is
    } else if (nd->a->kind == NIndex) {   // a place of struct type only its field
      if (check_expr(nd->a)) return 1;    // Sym says so: no field of an int. A bare
      d = place_sdef(nd->a);              // name answers as before, in the old order
      if (!d)                             // (and an element of a byte or int array
        return kerr(nd->line, "cannot take a field of this");   // is no struct place)
    } else {
      s = nd->a->sym;
      if (!s && late_static(nd->a->s, m)) return kerr(nd->line, m);
      if (!s) { sprintf(m, "no such name '%s'", nd->a->s); return kerr(nd->line, m); }
      if (region_open(nd, s)) return 1;
      if (mv_use(nd, s)) return 1;
      if (s->kind != KStruct && s->kind != KStructB)
        return kerr(nd->line, "cannot take a field of this");
      d = s->sdef;
    }
    i = field_index(d, nd->s);
    if (i < 0) { sprintf(m, "no field '%s' in '%s'", nd->s, d->name); return kerr(nd->line, m); }
    nd->val = i;                          // the field's position: the store arm rides it
    nd->sym = field_at(d, i);             // its Sym: the byte offset emit loads at,
    nd->field = 1;                        // and for a nested field the sdef too.
    if (nd->sym->kind == KBuf) {          // Phase 11 law 1: the ONE place-use hook
      place_name(pk, nd);                 // sits right after the stamp, so every
      if (mv_use_place(pk, nd->line))     // reader of a Buf place is covered: len,
        return 1;                         // index, push, clear, reserve, borrow,
    }                                     // clone and the split operands all walk
    return 0;                             // this arm. A moved ROOT has already
  }                                       // spoken above (law 1's phase-10 pin:
                                          // the root check fires FIRST and names
                                          // the root); field poison is what the
                                          // root check cannot see. A split or a
                                          // revival resolves its terminal INLINE
                                          // (the store arms), so this hook never
                                          // pre-empts the law that revives
  if (nd->kind == NArrNew || nd->kind == NBufNew)
    return kerr(nd->line, "an array wants a let with 'in'");
  if (nd->kind == NPush) {
    if (nd->a) {                              // the place form (phase 10): the
      if (!nd->sym) { sprintf(m, "no such name '%s'", nd->s); return kerr(nd->line, m); }
      if (check_expr(nd->a)) return 1;        // the NDot arm ran the ROOT's region
      if (!is_buf_place(nd->a))               // and use rules; past it, the
        return kerr(nd->line, "push wants a buf");   // terminal is the only Buf
      if (mv_flavour(nd->sym) == 1)     // phase 14 law 5 / 15 law 5: push
        return kerr(nd->line,            // through a SHARED returned borrow is
          "push wants a &mut borrow: a returned borrow is read-only");   // still a
      if (nd->sym->kind == KStructB && nd->sym->isparam && !nd->sym->ismut)
        return kerr(nd->line, "push wants a &mut borrow: this parameter is &");
      chk_arg = 0;                            // (the immutability law reads the
      check_expr(nd->b);                      // root: a field of a & parameter
      if (nd->b && nd->b->tk != KScalar) return kerr(nd->line, "push wants a scalar byte");
      return 0;                               // is no way to mutate through &)
    }
    if (!nd->sym && late_static(nd->s, m)) return kerr(nd->line, m);
    if (!nd->sym) { sprintf(m, "no such name '%s'", nd->s); return kerr(nd->line, m); }
    if (nd->sym->kind != KBuf && nd->sym->kind != KBufOwn)
      return kerr(nd->line, "push wants a buf");
    if (region_open(nd, nd->sym)) return 1;
    if (mv_use(nd, nd->sym)) return 1;
    if (mv_flavour(nd->sym) == 1)       // phase 14 law 5 / 15 law 5: a SHARED
      return kerr(nd->line,             // bound borrow is READ-ONLY, exactly
        "push wants a &mut borrow: a returned borrow is read-only");   // like a &
    if (nd->sym->kind == KBuf && nd->sym->isparam && !nd->sym->ismut)   // family's
      return kerr(nd->line, "push wants a &mut borrow: this parameter is &");
    // an OWNED buf parameter (KBufOwn) is not a read-only borrow: it pushes
    chk_arg = 0;
    check_expr(nd->b);
    if (nd->b && nd->b->tk != KScalar) return kerr(nd->line, "push wants a scalar byte");
    return 0;
  }
  if (nd->kind == NClear) {
    if (nd->a) {                              // the place form (phase 10), the
      if (!nd->sym) { sprintf(m, "no such name '%s'", nd->s); return kerr(nd->line, m); }
      if (check_expr(nd->a)) return 1;        // same rules as the push arm: the
      if (!is_buf_place(nd->a))               // root's region and use ran in the
        return kerr(nd->line, "clear wants a buf");   // NDot arm, the terminal is
      if (mv_flavour(nd->sym) == 1)     // phase 14 law 5 (the clear place form)
        return kerr(nd->line,            // / 15 law 5: shared refuses, mut runs
          "clear wants a &mut borrow: a returned borrow is read-only");
      if (nd->sym->kind == KStructB && nd->sym->isparam && !nd->sym->ismut)
        return kerr(nd->line, "clear wants a &mut borrow: this parameter is &");
      return 0;                               // what the statement mutates
    }
    if (!nd->sym && late_static(nd->s, m)) return kerr(nd->line, m);
    if (!nd->sym) { sprintf(m, "no such name '%s'", nd->s); return kerr(nd->line, m); }
    if (nd->sym->kind != KBuf && nd->sym->kind != KBufOwn)
      return kerr(nd->line, "clear wants a buf");
    if (region_open(nd, nd->sym)) return 1;
    if (mv_use(nd, nd->sym)) return 1;
    if (mv_flavour(nd->sym) == 1)       // phase 14 law 5 (the clear arm): the
      return kerr(nd->line,             // SHARED bound borrow's bytes are not
        "clear wants a &mut borrow: a returned borrow is read-only");   // its
    if (nd->sym->kind == KBuf && nd->sym->isparam && !nd->sym->ismut)   // name's
      return kerr(nd->line, "clear wants a &mut borrow: this parameter is &");
    return 0;
  }
  if (nd->kind == NAssign) {
    if (!nd->b && (sret_call(nd->a) || borrow_call(nd->a)))
      return bind_first(nd->a);               // p = mk(): rebinding an existing
                                              // name from a struct call stays
                                              // illegal (the binding law: only a
                                              // fresh let catches a value) - and
                                              // phase 14's named door reads the
                                              // same law: a borrow's TETHER is
                                              // captured at its bind, so only a
                                              // let may name one. A PLACE
                                              // store keeps walking: an owning field
                                              // names its own law (p.b = mk(); is
                                              // own_field_want's case, chk_litfresh
                                              // 0 - by law not by accident)
    if (nd->b) {                              // a store through a target node: the
      s2 = nd->b->a;                          // index store a[i] = v or the field
      if (s2 && (s2->kind == NDot            // store p.x = v (the board cc reads
                || s2->kind == NIndex)) {    // a triple -> as prose: the base lives
        while (s2 && (s2->kind == NDot       // here). A chained field store (Task
                    || s2->kind == NIndex))  // 2) walks down to the root first:
          s2 = s2->a;                         // every rule below reads the root,
        if (!s2) return kerr(nd->line, "no such name");   // bare, as one dot does
      }                                       // - and from Task 3 the walk
      if (!s2 || s2->kind != NVar || !s2->sym){    // crosses a struct element too
        if (s2 && s2->kind == NVar &&         // (a[i].x = v). The walk keys on the
            late_static(s2->s, m))            // BASE's shape, not the target's, so
          return kerr(nd->line, m);           // an index over a place (a[i][j])
        return kerr(nd->line, "no such name");   // walks to its root too: a base
      }                                       // that exists nowhere is the plain
      s = s2->sym;                            // one, and a base that exists says
      if (nd->b->kind == NIndex && nd->b->a != s2 && nd->b->a
          && nd->b->a->kind == NDot) {          // p.b[i] = v (phase 10): the base
        if (check_expr(nd->b->a)) return 1;     // is a place, and only a KBuf one
        if (is_buf_place(nd->b->a)) {           // indexes a byte. The NDot arm ran
          if (mv_flavour(s) == 1)       // phase 14 law 5 / 15: a SHARED borrow
            return kerr(nd->line,       // lends READ-ONLY bytes - the store
              "cannot store through a returned borrow: it is read-only");   // family
          if (s->kind == KStructB && s->isparam && !s->ismut)  // the root's rules
            return kerr(nd->line,               // on the walk; a & parameter is
              "cannot store through a &: this parameter is not &mut");
          chk_arg = 0;                          // read-only, as for a name's.
          check_expr(nd->b->b);
          if (nd->b->b && nd->b->b->tk != KScalar) return kerr(nd->line, "an index wants an int");
          check_expr(nd->a);
          if (nd->a && nd->a->tk != KScalar) return kerr(nd->line, "an array element wants a scalar");
          return 0;                             // the value arm's own wording,
        }                                       // as the Buf name store uses it
      }                                         // since phase 2
      if (nd->b->kind == NIndex && nd->b->a != s2)   // what actually fails. The
        return kerr(nd->line, "indexing wants an array");   // read arm's own words
                                               // for a place that indexes a
                                               // non-array, not "no such name"
      if (nd->b->kind == NDot) {              // a field store mirrors the index
        if (s->kind != KStruct && s->kind != KStructB   // store below: the region,
            && !is_arr_struct(s))             // the mut rule, a scalar value. An
          return kerr(nd->line, "cannot take a field of this");    // owned parameter
        if (is_arr_struct(s)) {               // mutates its own name; a struct
          s3 = nd->b->a;                      // array's NAME has no fields, only
          while (s3 && s3->kind != NIndex)    // its elements do - somewhere below
            s3 = s3->a;                       // the terminal dot the path crosses
          if (!s3) return kerr(nd->line, "cannot take a field of this");   // one
        }                                     // (a[i].x, a[i].t.x, ...)
        if (region_open(nd, s)) return 1;     // the region and move rules read
        if (mv_use(nd, s)) return 1;          // the root, as they always have
        if (mv_flavour(s) == 1)         // phase 14 law 5 / 15: no store through
          return kerr(nd->line,         // a SHARED returned borrow, field or byte
            "cannot store through a returned borrow: it is read-only");   // alike
        if (s->kind == KStructB && s->isparam && !s->ismut)
          return kerr(nd->line, "cannot store through a &: this parameter is not &mut");
        d = s->sdef;
        if (nd->b->a->kind == NDot) {         // a chain (o.i.x = 6): the read arm
          if (check_expr(nd->b->a)) return 1; // resolves the inner dots (its field
          fs = nd->b->a->sym;                 // Sym must be a struct to carry on
          if (!fs || fs->kind != KStruct)     // into), and the last dot reads the
            return kerr(nd->line, "cannot take a field of this");   // sdef it left
          d = fs->sdef;
        } else if (nd->b->a->kind == NIndex) { // an element (a[i].x = 6): the read
          if (check_expr(nd->b->a)) return 1; // arm resolves the element place, and
          d = place_sdef(nd->b->a);           // the element's sdef is where the
          if (!d)                             // field's name resolves
            return kerr(nd->line, "cannot take a field of this");
        }
        i = field_index(d, nd->b->s);
        if (i < 0) { sprintf(m, "no field '%s' in '%s'", nd->b->s, d->name);
                     return kerr(nd->line, m); }
        nd->b->val = i;                       // the position stays stamped (Task 2's
        nd->b->sym = field_at(d, i);          // store arm reuses it); emit's store
                                              // reads the field Sym's BYTE offset
        if (nd->b->sym && nd->b->sym->kind == KBuf) {   // p.b = q (phase 11 law 3):
          nb = nerr;                           // the field store REVIVES. The one
          if (check_owning_field(nd, nd->a))   // legal value is a LIVE owned Buf
            return 1;                          // NAME: check_owning_field's force
          if (nerr != nb) return 1;            // moves it in citing THIS store,
          place_name(pk, nd->b);               // and the door comes back to life.
          rk = mv_place_root(nd->b);           // p.b = mk() and every other shape
          i = -1;                              // keep refusing THERE (chk_litfresh
          if (rk) i = mv_find(rk);             // is 0 at a store position - by law
          mv_bind_place(pk, (i >= 0) ? mvdep[i] : regchkn, 0);   // not by accident,
          return 0;                            // and the revive writes state in
        }                                      // place under the same key: L1)
        chk_arg = 0;
        if (nd->b->sym && nd->b->sym->kind == KStruct
            && nd->a && nd->a->kind == NStructNew) {   // the whole-place store
          slf = chk_litfresh; chk_litfresh = 1;        // materializes: the literal's
          check_expr(nd->a);                           // owning fields take the same
          chk_litfresh = slf;                          // fresh-call shape a let build
        } else check_expr(nd->a);                      // gives them (law 4's store)
        if (nd->b->sym && nd->b->sym->kind == KStruct) {   // a struct-typed place
          fs = nd->b->sym;                    // takes a WHOLE value (Semantics 4):
          if (nd->a && nd->a->kind == NStructNew) {   // a literal is judged twice,
            if (def_find(nd->a->s) != fs->sdef) {     // the TYPE first (a doubly
              sprintf(m, "a struct field wants a value of type '%s'",   // wrong store
                      fs->sdef->name);        // says what is wrong with the value
              return kerr(nd->line, m);       // before what is wrong with the form)
            }
            if (nd->a->s2)                    // the 'in' binds a fresh name: a
              return kerr(nd->line, "a place store wants a bare literal (no 'in')");   // place
            place_name(pk, nd->b);            // Law 4: the materialized place is
            mv_revive_prefix(pk);             // born whole - every entry prefixed
            return 0;                         // with it revives IN PLACE (never
          }                                   // removed: the rows pair by index).
                                              // walk above already ran check_struct_lit
          sprintf(m, "a struct field wants a bare literal of type '%s'",   // the law
                  fs->sdef->name);            // is literal-ONLY: a name holds a
          return kerr(nd->line, m);           // value of exactly this type and is
        }                                     // still not a store's answer
        if (nd->a && nd->a->tk != KScalar) return kerr(nd->line, "a struct field wants a scalar");
        return 0;
      }
      if (s->kind != KArrByte && s->kind != KArrInt && s->kind != KBuf
          && s->kind != KBufOwn && !is_arr_struct(s))   // an owned param indexes too
        return kerr(nd->line, "cannot index this");
      if (region_open(nd, s)) return 1;
      if (mv_use(nd, s)) return 1;
      if (mv_flavour(s) == 1)           // phase 14 law 5 / 15: the SHARED bound
        return kerr(nd->line,           // borrow indexes READ-only too
          "cannot store through a returned borrow: it is read-only");
      if (s->kind == KBuf && s->isparam && !s->ismut)  // a & parameter is read-only
        return kerr(nd->line, "cannot store through a &: this parameter is not &mut");
      chk_arg = 0;
      check_expr(nd->b->b);
      if (nd->b->b && nd->b->b->tk != KScalar) return kerr(nd->line, "an index wants an int");
      check_expr(nd->a);
      if (is_arr_struct(s)) {                 // an element of a struct array is a
        if (nd->a && nd->a->kind == NStructNew) {   // PLACE: it takes a whole value
          if (def_find(nd->a->s) != s->sdef) {      // of the element's own type
            sprintf(m, "an array element wants a value of type '%s'",   // (Semantics
                    s->sdef->name);         // 4: check_struct_lit ran with the
            return kerr(nd->line, m);       // field arm). Type before form, the
          }                                 // field arm's order: a wrong literal
          if (nd->a->s2)                    // says so even when it also rides 'in'
            return kerr(nd->line, "a place store wants a bare literal (no 'in')");
          return 0;
        }
        sprintf(m, "an array element wants a bare literal of type '%s'",   // literal-
                s->sdef->name);             // only, element side: a name of the
        return kerr(nd->line, m);           // element's own type is still not an
      }                                     // element store's answer
      if (nd->a && nd->a->tk != KScalar) return kerr(nd->line, "an array element wants a scalar");
      return 0;
    }
    if (!nd->sym && late_static(nd->s, m)) return kerr(nd->line, m);
    if (!nd->sym) { sprintf(m, "no such name '%s'", nd->s); return kerr(nd->line, m); }
    s = nd->sym;
    if (s->kind == KConst && s->isconst) {      // refuse the name while it is still a
                                                // const (isconst, not the kind alone:
                                                // 11 doubles as KArrStruct, whose
                                                // array law refuses below on its own)
      sprintf(m, "'%s' is a const: it cannot be assigned to", nd->s);   // name: read on
      return kerr(nd->line, m);                 // as a use it would fold to a literal
    }
    if (mv_borrowed(s)) {                   // phase 14 law 5: the bound borrow
      sprintf(m, "cannot reassign '%s': a bound borrow keeps its target", nd->s);
      return kerr(nd->line, m);             // name keeps its referent (one short
    }                                       // borrow-flavoured sentence, ahead
    if (is_ref_param(s)) {                  // of the & parameter's own wording)
      sprintf(m, "borrow '%s' cannot be assigned to", nd->s);   // a borrowed name cannot re-lend the
      return kerr(nd->line, m);             // slot it borrows
    }
    if (s->kind == KBuf || s->kind == KBufOwn || s->kind == KStruct
        || s->kind == KArrByte || s->kind == KArrInt
        || is_arr_struct(s)) {                // a whole-name store
      if (s->isstatic)                      // a static keeps the one block main
        return kerr(nd->line, "an array is assigned element by element");
      if (s->kind == KArrByte || s->kind == KArrInt
          || is_arr_struct(s)) {            // arrays never travel in one word
        sprintf(m, "arrays cannot be moved or assigned: use clone '%s' in r; to copy,"
                   " or &%s to borrow", nd->s, nd->s);    // (Semantics 9: a struct
        return kerr(nd->line, m);           // array is an array, one law)
      }
      if (region_open(nd, s)) return 1;
      chk_arg = 0;
      if (nd->a && nd->a->kind == NStructNew) {   // rebind to a fresh literal:
        if (s->kind != KStruct || def_find(nd->a->s) != s->sdef) {  // the let's
          sym_word(w1, s);                        // region rule and the field
          arg_word(w2, nd->a);                    // checks are the let's, shared
          sprintf(m, "assigning to '%s': wants %s, this is %s", nd->s, w1, w2);
          return kerr(nd->line, m);
        }
        if (rebind_region(nd, s, 0)) return 1;   // the statement must sit in
        if (lit_in_region(nd, nd->a)) return 1;  // the target's own region
        slf = chk_litfresh; chk_litfresh = 1;    // a rebind to a fresh literal is
        check_struct_lit(nd->a);                 // a MATERIALISATION: its owning
        chk_litfresh = slf;                      // fields take the same fresh-call
        mv_bind(s->name, regchkn, nd->line);          // re-owning revives the name (the old
        mv_revive_prefix(s->name);               // Law 4: the new block is born
        return 0;                           // whole - the prefixed entries revive
      }                                     // IN PLACE (never removed: rows pair
                                              // by index) and p.b = mk(); reads
                                              // the fresh call's header
      if (nd->a && nd->a->kind == NClone) { // rebind to a fresh copy: the clone's
        check_expr(nd->a);                  // arms spoke for the operand, and
        if (nd->a->a && is_buf_place(nd->a->a)) {   // z = clone p.b in r (law 5):
          if (!(s->kind == KBuf || s->kind == KBufOwn)) {  // the binding arm widens
            sym_word(w1, s);                // to the place operand, mirroring
            strcpy(w2, "a Buf");            // the name law exactly: the target
            sprintf(m, "assigning to '%s': wants %s, this is %s", nd->s, w1, w2);
            return kerr(nd->line, m);       // re-owns the fresh deep copy, the
          }                                 // source's door stays LIVE (clone is
          if (rebind_region(nd, s, 0)) return 1;   // a USE) and the target revives
          mv_bind(s->name, regchkn, nd->line);
          return 0;
        }
        if (nd->a->a && nd->a->a->kind == NVar && nd->a->a->sym) {
          src = nd->a->a->sym;              // the copy lands in the target's
          ok = 0;                           // slot: the target's own region
          if ((s->kind == KBuf || s->kind == KBufOwn)
              && (src->kind == KBuf || src->kind == KBufOwn)) ok = 1;
          if (s->kind == KStruct
              && src->kind == KStruct && src->sdef == s->sdef) ok = 1;
          if (!ok) {
            sym_word(w1, s);
            arg_word(w2, nd->a);
            sprintf(m, "assigning to '%s': wants %s, this is %s", nd->s, w1, w2);
            return kerr(nd->line, m);
          }
          if (rebind_region(nd, s, 0)) return 1;
          mv_bind(s->name, regchkn, nd->line);        // the source stays live: only the
          return 0;                         // target re-owns
        }
        return 0;
      }
      check_expr(nd->a);                    // the RHS walk speaks first: a moved
      if (nd->a && nd->a->kind == NBorrow)  // source is named there, and a
        return 1;                           // borrow by its own position rule
      if (is_buf_place(nd->a)) {            // z = p.b (phase 11 law 2): the split
        place_name(pk, nd->a);              // rebind. The RHS walk judged the door
        rp = nd->a;                         // (the hook) and the root; a STATIC or
        while (rp->kind != NVar) rp = rp->a;   // a BORROW root cannot move - the
        rs = rp->sym;                       // isstatic-guard-first precedent and
        if (rs && rs->isstatic) {           // law 8's borrow wall keep their
          sprintf(m, "cannot move '%s': static values do not move", rs->name);   // families
          return kerr(nd->line, m);
        }
        if (rs && is_ref_param(rs))         // splitting a BORROWED struct's field
          return split_field(nd->line);     // is the out-of-scope shape: the
        if (s->kind == KStruct              // split wording keeps that case
            && !(s->kind == KBuf || s->kind == KBufOwn)) {   // the target reads a
          sym_word(w1, s);                  // Buf slot or it is the wants family
          strcpy(w2, "a Buf");              // (the field's block is a Buf header)
          sprintf(m, "assigning to '%s': wants %s, this is %s", nd->s, w1, w2);
          return kerr(nd->line, m);
        }
        if (mv_dead(pk)) return 1;          // the walk (the hook) spoke: once
        if (rebind_region(nd, s, rs)) return 1;  // the place's ROOT as the src -
                                                 // the region law mirrors `z = p;`
                                                 // EXACTLY (a field's block lives
                                                 // in the root's region)
        mv_move_place(pk, rs ? rs->name : 0, nd->a->line);   // poison the door citing
        mv_bind(s->name, regchkn, nd->line);        // this line, and z re-owns (a
        return 0;                           // moved z revives: the old block is
      }                                     // the documented leak)
      if (is_compound_name(nd->a)) {        // a bare name: it moves into the
        src = nd->a->sym;                   // target's slot
        if (src == s) {
          i = mv_find(nd->s);                // a moved self-move: the RHS walk
          if (!(i >= 0 && mvstate[i] == MOVED)) {  // just said use-after-move;
            sprintf(m, "cannot move '%s' into itself", nd->s);  // a live one
            return kerr(nd->line, m);                          // hears it here
          }
          return 1;
        }
        if (src->isstatic) {
          sprintf(m, "cannot move '%s': static values do not move", nd->a->s);
          return kerr(nd->line, m);
        }
        if (is_ref_param(src)) {
          sprintf(m, "cannot move '%s': a borrow does not move", nd->a->s);
          return kerr(nd->line, m);
        }
        if ((s->kind == KBuf || s->kind == KBufOwn)
            && src->kind != KBuf && src->kind != KBufOwn) {
          sym_word(w1, s);
          arg_word(w2, nd->a);
          sprintf(m, "assigning to '%s': wants %s, this is %s", nd->s, w1, w2);
          return kerr(nd->line, m);
        }
        if (s->kind == KStruct
            && !(src->kind == KStruct && src->sdef == s->sdef)) {
          sym_word(w1, s);
          arg_word(w2, nd->a);
          sprintf(m, "assigning to '%s': wants %s, this is %s", nd->s, w1, w2);
          return kerr(nd->line, m);
        }
        if (rebind_region(nd, s, src)) return 1;  // target and source must sit
        mv_move(src, nd->line);                   // in the region the target
        mv_bind(s->name, regchkn, nd->line);                // was bound in
        if (src->kind == KStruct)               // Law 4: the rebind-move carries
          mv_carry(src->name, s->name, nd->line);   // the dead doors too - and the
        return 0;                               // destination's own doors revive
      }
      if (is_arr_name(nd->a)) return 0;     // an array source: the NVar arm spoke
      if (s->kind == KStruct)               // anything else is not a whole value:
        return kerr(nd->line, "a struct is assigned field by field");
      return kerr(nd->line, "an array is assigned element by element");
    }
    chk_arg = 0;
    check_expr(nd->a);
    if (nd->a && nd->a->tk != KScalar && !is_arr_name(nd->a)
        && nd->a->kind != NBorrow)          // a move or a misplaced borrow: the child
      return kerr(nd->line, "only scalars can be stored");   // named the reason
    return 0;
  }
  if (nd->kind == NCall) return check_call(nd);
  if (nd->kind == NBin) {                   // every operator (comparisons included)
    chk_arg = 0;                            // reads scalars; a compound operand is
    check_expr(nd->a);                      // a type error here, an array excepted:
    check_expr(nd->b);                      // its own arm already named it
    if (nd->a && nd->a->tk != KScalar && !is_arr_name(nd->a))
      return place_as_scalar(nd, nd->a, "arithmetic wants scalars");
    if (nd->b && nd->b->tk != KScalar && !is_arr_name(nd->b))
      return place_as_scalar(nd, nd->b, "arithmetic wants scalars");
    return 0;
  }
  if (nd->kind == NIndex) {
    if (sret_call(nd->a))                     // mk()[0]: the select arm of the
      return bind_first(nd->a);               // binding law, the index shape
    if (nd->a && nd->a->kind == NStr) {          // a literal's byte (phase 1)
      chk_arg = 0;
      check_expr(nd->b);
      if (nd->b && nd->b->tk != KScalar) return kerr(nd->line, "an index wants an int");
      return 0;
    }
    if (nd->a && nd->a->kind == NDot) {           // p.b[i], r.g.b[i] (phase 10):
      if (check_expr(nd->a)) return 1;            // a Buf place indexes like the
      if (!is_buf_place(nd->a))                   // name does - the NDot arm ran
        return kerr(nd->line, "indexing wants an array");   // the root's region and
      chk_arg = 0;                                // use rules on the walk, and
      check_expr(nd->b);                          // the terminal Sym is the field
      if (nd->b && nd->b->tk != KScalar) return kerr(nd->line, "an index wants an int");
      return 0;                                   // the emitter reads through
    }
    if (!nd->a || nd->a->kind != NVar)
      return kerr(nd->line, "indexing wants an array");
    s = nd->a->sym;
    if (!s) return kerr(nd->line, "indexing wants an array");
    if (s->kind != KArrByte && s->kind != KArrInt && s->kind != KBuf
        && s->kind != KBufOwn && !is_arr_struct(s))
      return kerr(nd->line, "cannot index this");
    if (region_open(nd, s)) return 1;
    if (mv_use(nd, s)) return 1;
    chk_arg = 0;
    check_expr(nd->b);
    if (nd->b && nd->b->tk != KScalar) return kerr(nd->line, "an index wants an int");
    return 0;                               // a struct array's element is a place of
                                            // that struct: expr_kind reads it off the
                                            // array symbol, and every consumer that
                                            // wants a value refuses it
  }
  if (nd->kind == NUn) {
    chk_arg = 0;
    check_expr(nd->a);
    if (nd->a && nd->a->tk != KScalar && !is_arr_name(nd->a))
      return place_as_scalar(nd, nd->a, "arithmetic wants scalars");
    return 0;
  }
  if (nd->kind == NLet) {
    chk_arg = 0;
    if (nd->sym) {                       // review-fix F1: stamp the bound name
      nd->sym->rgen = 0;                 // with its birth region's IDENTITY -
      if (nd->sym->depth &&              // the open stack's region AT ITS
          nd->sym->depth <= regchkn)     // parse-stamped depth is the one it
        nd->sym->rgen = reggenv[nd->sym->depth - 1];   // was born in
    }
    if (nd->a && (nd->a->kind == NArrNew || nd->a->kind == NBufNew
                  || nd->a->kind == NStructNew
                  || (nd->a->kind == NStr && nd->a->s2))) {   // the region
      if (lit_in_region(nd, nd->a)) {         // a refusal about the REGION stamps
        if (nd->a->kind == NStructNew) {      // the let's name with the shape it
          d = def_find(nd->a->s);             // would have owned (arrays ride
          if (d) {                            // parse's stamp, so their follow-ups
            nd->sym->kind = KStruct;          // say nothing more). Task 3 gives
            nd->sym->size = d->size;          // structs the same law: the region
            nd->sym->sdef = d;                // message is the ONLY one a bad 'in'
          }                                   // writes
        }
        return 1;
      }
      if (nd->a->kind == NStr) {                  // a literal bound to a name: the
        if (nd->a->val > 256) {                   // name owns a fresh standard Buf
          sprintf(m, "a string of %d bytes does not fit a Buf", nd->a->val);   // (emit
          return kerr(nd->line, m);               // copies: cap 256 stays, so the
        }                                         // name pushes from byte one, and
        nd->sym->kind = KBuf;                     // the literal's .Ldata bytes are
        mv_bind(nd->sym->name, regchkn, nd->line);   // never written through it)
        return 0;                                 // (an owner like any fresh Buf)
      }
      if (nd->a->kind == NStructNew) {           // the let's name owns the struct:
        slf = chk_litfresh; chk_litfresh = 1;    // a FRESH build: its field words
        d = check_struct_lit(nd->a);             // may be struct calls (the binding
        chk_litfresh = slf;                      // law's literal position writes
        if (d) {                                 // their values into the field slots)
          nd->sym->kind = KStruct;               // fields resolve against
          nd->sym->size = d->size;
          nd->sym->sdef = d;
        }
        mv_bind(nd->sym->name, regchkn, nd->line);         // a fresh owned value: the table
        return 0;                                // holds it live from here
      }
      if (nd->a->kind == NBufNew) mv_bind(nd->sym->name, regchkn, nd->line);   // (arrays stay
      if (nd->a->kind == NArrNew &&                                //  out: they
          (nd->a->off < 0 || nd->a->off > POOL / nd->a->val)) {    //  never move)
        sprintf(m, "an array of %d elements does not fit the pool", nd->a->off);
        return kerr(nd->line, m);        // a wrapping or pool-sized count would defeat
      }                                  // both the arena bound and the bounds check
      if (nd->a->kind == NArrNew) mv_reset(nd->sym);   // an array re-binding revives
      return 0;
    }
    if (sret_call(nd->a)) {                   // let p = mk(); / let p = mk() in r; :
      g = sret_call(nd->a);                   // the binding law's own position —
      if (nd->a->s2) {                        // the call's value lands in this
        if (lit_in_region(nd, nd->a)) {       // fresh name's slot. Here 'in r' is
          nd->sym->kind = sret_kind(g);       // optional (a bare let binds the
          if (g->retstruct)                   // call's value to this name; the
            nd->sym->size = g->retstruct->size;   // literal path above is stricter —
          nd->sym->sdef = g->retstruct;       // it REFUSES a bare struct literal).
          return 1;                           // When it names one it must be the
        }                                     // innermost open. A refusal stamps
      }                                       // the name first (the literal path's
      if (check_expr(nd->a))                  // law, Task 3): the region speaks
        return 1;                             // once and the follow-ups resolve
      nd->sym->kind = sret_kind(g);           // silently. The call walks FIRST:
      if (g->retstruct)                       // its arguments and contracts speak
        nd->sym->size = g->retstruct->size;   // before the binding is stamped
      nd->sym->sdef = g->retstruct;           // (stamped or refused). Phase 9
      mv_bind(nd->sym->name, regchkn, nd->line);   // law 6: a -> buf call binds this
      return 0;                               // name a KBuf (the literal-bound
    }                                         // Buf's check-side shape: len/index/
                                              // push/borrow/clone/move all see it)
    if (borrow_call(nd->a)) {                 // let c = lent(&g); / let c = lent(&g)
      g = borrow_call(nd->a);                 // in r; : the NAMED door (phase 14
      if (nd->a->s2) {                        // law 1) - the sret bind's shape,
        if (lit_in_region(nd, nd->a)) {       // mirrored: 'in' optional, and the
          nd->sym->kind = g->retstruct ? KStruct : KBuf;   // innermost-open law
          if (g->retstruct)                   // when named. A refusal stamps the
            nd->sym->size = g->retstruct->size;   // name first (the literal
          nd->sym->sdef = g->retstruct;       // path's law): the region speaks
          return 1;                           // once, follow-ups resolve
        }                                     // silently.
      }
      if (check_expr(nd->a))
        return 1;                             // arguments and contracts first
      nd->sym->kind = g->retstruct ? KStruct : KBuf;
      if (g->retstruct) {
        nd->sym->size = g->retstruct->size;
        nd->sym->sdef = g->retstruct;
      }
      i = mv_bind(nd->sym->name, regchkn, nd->line);   // a row comes free with the
      if (i >= 0)                                      // binding; the FLAVOUR is
        mvbflag[i] = (g->retmut ? 2 : 1)               // the ARROW's (phase 15 law
                     + (fn_has_owned_param(g) ? 2 : 0);// 4): -> &mut stamps 2, -> &
                                               // stamps 1 - and an OWNED parameter
                                               // in the signature adds the region
                                               // guard (law 3, fix 2: 3 shared +
                                               // guard, 4 writable + guard), so
                                               // the row is judged by its region
                                               // AS WELL AS its tethers
      mv_tether_capture(nd->a, g, i);          // the capture runs for EVERY
                                               // signature (dropping it here - the
                                               // first fix - deleted law 1's move
                                               // death: a mixed-signature result
                                               // that really did come from a lend
                                               // argument outlived the name that
                                               // moved); the guard is the row's
                                               // SECOND, independent death
      return 0;
    }
    check_expr(nd->a);
    if (is_buf_place(nd->a)) {              // let z = p.b (phase 11 law 2): the
      place_name(pk, nd->a);                // SPLIT. The walk's hook judged the
      rp = nd->a;                           // door LIVE (or spoke), the root read
      while (rp->kind != NVar) rp = rp->a;  // live; the isstatic guard keeps the
      rs = rp->sym;                         // family's FIRST-position precedent
      if (rs && rs->isstatic) {             // and a BORROWED root stays with law
        sprintf(m, "cannot move '%s': static values do not move", rs->name);
        return kerr(nd->line, m);           // 8's wall: the struct moves, not
      }                                     // the field. z owns the moved header
      if (rs && is_ref_param(rs))           // as an ordinary root entry - fully
        return split_field(nd->line);       // independent of p (its poison is a
      if (mv_dead(pk)) return 1;            // plain mv_use on the name)
      nd->sym->kind = KBuf;                 // the FULL Buf surface (len, index
      mv_bind(nd->sym->name, regchkn, nd->line);   // r+w, push, reserve, clear,
      mv_move_place(pk, rs ? rs->name : 0, nd->a->line);   // &z lend, clone, move)
      return 0;                             // sees a plain KBuf name
    }
    if (nd->a && nd->a->kind == NClone) {     // let with a clone: the fresh name
      if (nd->a->a && is_buf_place(nd->a->a)) {  // owns the copy: its kind is the
        nd->sym->kind = KBuf;                // source's kind and layout (the
        nd->sym->sdef = 0;                   // NClone arm judged operand, region
        mv_bind(nd->sym->name, regchkn, nd->line);   // and the dead-field scan).
        return 0;                            // Law 5: the arm WIDENS to the place
      }                                      // operand, mirroring the name law
      if (nd->a->a && nd->a->a->kind == NVar  // (stamp, mv_bind, the same
          && nd->a->a->sym) {                 // lit_in_region law)
        s = nd->a->a->sym;                    // NClone arm judged operand and
        nd->sym->kind = s->kind;              // in-region above). A local owns
        if (nd->sym->kind == KBufOwn)         // a buf as a plain KBuf name:
          nd->sym->kind = KBuf;               // isparam says which one borrows
        nd->sym->size = s->size;
        nd->sym->sdef = s->sdef;
        if (s->kind == KArrByte || s->kind == KArrInt
            || is_arr_struct(s)) {            // an array clone
          i = 1;                                          // binds a new array
          if (s->kind == KArrInt) i = 4;                  // of the same count
          if (is_arr_struct(s)) i = s->sdef->size;        // (the NArrNew fit
          if (s->size < 0 || s->size > POOL / i) {        // check, on the element's
            sprintf(m, "an array of %d elements does not fit the pool", s->size);   // bytes)
            return kerr(nd->line, m);                     // 1, 4 or a struct's)
          }
        }
        if (nd->sym->kind == KBuf || nd->sym->kind == KStruct)
          mv_bind(nd->sym->name, regchkn, nd->line);    // a fresh owner, live from here
        else mv_reset(nd->sym);                 // an array clone binds an array
      }                                       // (arrays stay out: they never
      return 0;                               // move, so no mv_bind: the name
    }                                         // revives through the clear)
    if (nd->a && is_compound_name(nd->a)) {   // let q = p: the name moves. A
      s = nd->a->sym;                         // moved source and an array were
      if (!is_arr_name(nd->a)) {              // named by the NVar arm above
        if (!strcmp(nd->a->s, nd->sym->name)) {
          sprintf(m, "cannot move '%s' into itself", nd->a->s);
          return kerr(nd->line, m);
        }
        if (s->isstatic) {
          sprintf(m, "cannot move '%s': static values do not move", nd->a->s);
          return kerr(nd->line, m);
        }
        if (is_ref_param(s)) {
          sprintf(m, "cannot move '%s': a borrow does not move", nd->a->s);
          return kerr(nd->line, m);
        }
        mv_move(s, nd->a->line);           // the let node's line lands late (the
        mv_bind(nd->sym->name, regchkn, nd->a->line);   // ';' is read before it is
                                           // built): the MOVING line, cap msg incl.
        if (s->kind == KStruct)            // Law 4 (CRITICAL): a whole-struct
          mv_carry(nd->a->s, nd->sym->name, nd->a->line);   // move CARRIES its dead field doors
        nd->sym->kind = s->kind;           // (copy-bind + tombstone, L1). The
        nd->sym->size = s->size;           // new name owns: its slot gets the
        nd->sym->sdef = s->sdef;           // same block, so it answers with the
      }                                    // source's kind (and struct) for use
      return 0;                            // and for re-owning from here on
    }
    if (nd->a && is_struct_place(nd->a))        // a sub-place bound to a name (phase 7
      return kerr(nd->line, "cannot bind a field of a struct to a name: take its"     // Non-goals):
                            " fields, or borrow the whole name with &");               // a place is not
    if (nd->a && nd->a->tk != KScalar && !is_arr_name(nd->a)     // a value to own, and
        && nd->a->kind != NBorrow)          // a misplaced borrow: the child named
      return kerr(nd->line, "a let binds a scalar or an array"); // the reason
    mv_reset(nd->sym);                     // a scalar re-binding: revive the name
    return 0;
  }
  if (nd->kind == NLen) {
    chk_arg = 0;
    if (nd->a && nd->a->kind == NDot) {       // len p.b (phase 10): a place ends
      if (check_expr(nd->a)) return 1;        // in a KBuf field or it wants a
      if (is_buf_place(nd->a)) return 0;      // string - the NDot arm ran the
      return kerr(nd->line, "len wants a string, a buf or a buf field");   // root's
    }                                         // region and use rules on the walk
    if (nd->a && nd->a->kind == NVar) {       // a compound base reads through len
      s = nd->a->sym;                          // only: no check_expr tripwire
      if (!s && late_static(nd->a->s, m)) return kerr(nd->line, m);
      if (!s) { sprintf(m, "no such name '%s'", nd->a->s); return kerr(nd->line, m); }
      if (region_open(nd, s)) return 1;
      if (mv_use(nd, s)) return 1;
      if (s->kind == KBuf || s->kind == KBufOwn || s->kind == KArrByte
          || s->kind == KArrInt || is_arr_struct(s)) return 0;   // len counts elements,
      return kerr(nd->line, "len wants a string, a buf or an array");   // whatever an
                                            // element is (Semantics 6)
    }
    check_expr(nd->a);
    if (nd->a && nd->a->kind == NStr) return 0;                 // folded at parse
    return kerr(nd->line, "len wants a string, a buf or an array");
  }
  if (nd->kind == NIf) {
    if (sret_call(nd->a))                     // the if-expression refuse (binding
      return bind_first(nd->a);               // law: branches materialize
    chk_arg = 0;                              // different blocks)
    check_expr(nd->a);
    if (nd->a && nd->a->tk != KScalar && !is_arr_name(nd->a))
      return place_as_scalar(nd, nd->a, "arithmetic wants scalars");   // the test reads a word
    chk_if(nd);                       // the arms, against snapshots, joined
    return 0;
  }
  if (nd->kind == NWhile) {
    if (nd->a && sret_call(nd->a))            // the bind-first law again: the
      return bind_first(nd->a);               // while's test is a position that
    chk_arg = 0;                              // reads a value, not one that
    check_expr(nd->a);                        // binds one
    if (nd->a && nd->a->tk != KScalar && !is_arr_name(nd->a))
      return place_as_scalar(nd, nd->a, "arithmetic wants scalars");   // as in the if's test
    // The loop rule: condition and body are checked once against the entry
    // state. A name the body moved is moved at the loop exit (a second pass
    // would double-move it) unless a re-own at the body's top statement level
    // revives it on every pass. A use positioned BEFORE the body's own move
    // (take(p) as the body's statement, a condition read) is validated live
    // at entry yet runs again with the name moved on pass 2 - the exit-state
    // poison alone cannot see that, so when the exit state holds any MOVED
    // entry the body is re-walked ONCE against it (controller ruling: one
    // bounded re-entry walk, not fixpoint iteration - mv_secondwalk keeps
    // nested loops from re-entering it, and the walk runs on a shadow copy
    // of the state, restored after, see below). Nested loops share one flag epoch: only the
    // outermost loop zeroes it, so an inner move poisons at the inner exit
    // too - sound, and the inner body is no top level, so its re-owns cannot
    // clear (the conservatism is deliberate: chk_top is 1 only for the
    // outermost loop, outside any if arm). A break or a continue is the one
    // pair of paths no flag may miss: each leaves the pass in a way that can
    // skip a later re-own (a break straight out of the loop, a continue
    // around the body to the next pass), so a name moved where one sits
    // joins the loop exit through mvesc - sticky, because the re-own they
    // skip is exactly the one that clears mvbody (controller ruling: the
    // false positive is one restructurable pattern, the false negative is
    // the double pass this checker exists to reject). The scope belongs to
    // this loop alone: a nested loop's escapes land where that loop lands
    // (a nested break into the OUTER body, where a later top-level re-own
    // does cover them; a continue never leaves its own loop), so this loop's
    // scope is consumed at its exit (into mvstate) and the saved one is
    // restored from the per-loop stack - a slot would serve one loop, but
    // three nested the third entry clobbers the first loop's marks. A full
    // stack shares the enclosing scope instead: over-poisons, never misses.
    if (mv_secondwalk) {                // a nested loop inside a re-entry
      chk_depth = chk_depth + 1;        // walk: check the body read-only
      check_stmts(nd->b);               // against the shared state, no
      chk_depth = chk_depth - 1;        // bookkeeping and no walk of its own
      return 0;
    }
    if (!chk_loop) {
      i = 0;
      while (i < 64) { mvbody[i] = 0; mvesc[i] = 0; i = i + 1; }
    }
    sv = chk_top;
    sl = chk_loop;
    chk_top = 0;
    if (!chk_loop && !chk_ifn) chk_top = 1;
    chk_loop = 1;
    sp = 0;
    if (mvessp < 16) {
      eb = mvessp * 64;
      i = 0;
      while (i < 64) { mvesave[eb + i] = mvesc[i]; mvesc[i] = 0; i = i + 1; }
      mvessp = mvessp + 1;
      sp = 1;
    }
    nb = nerr;                        // this body's own error baseline
    chk_depth = chk_depth + 1;
    check_stmts(nd->b);
    chk_depth = chk_depth - 1;
    i = 0;
    while (i < mvn) {                     // the exit rule, this loop's mvesc
      if (mvbody[i] || mvesc[i]) {        // still in place
        mvstate[i] = MOVED;
        if (mvline[i] == 0) mvline[i] = nd->line;  // moved, then re-owned
      }                                           // inside an arm: cite the
      i = i + 1;                                  // loop as the move
    }
    if (sp) {
      mvessp = mvessp - 1;                // then the saved outer scope
      eb = mvessp * 64;
      i = 0;
      while (i < 64) { mvesc[i] = mvesave[eb + i]; i = i + 1; }
    }
    chk_loop = sl;
    chk_top = sv;
    // The bounded re-entry walk (the ruling above): once, against the exit
    // state on a SHADOW copy of it - the walk models a genuine second pass,
    // so a body-top re-own revives during it, and the state the loop leaves
    // is restored byte-for-byte (one region is enough: the trigger is guarded
    // by mv_secondwalk, so a walk can never nest another). Skipped when the
    // body's first walk already reported: that message would only repeat.
    re = 0;
    if (!mv_secondwalk) {
      i = 0;                            // the poison loop just merged
      while (i < mvn) {                 // mvbody and mvesc into mvstate
        if (mvstate[i] == MOVED) re = 1;
        i = i + 1;
      }
    }
    if (re && nerr == nb) {
      i = 0;
      while (i < 64) {                  // the shadow save: ten arrays, flat
        mvssav[i] = mvstate[i];
        mvssav[64 + i] = mvline[i];
        mvssav[128 + i] = mvesc[i];
        mvssav[192 + i] = mvdep[i];
        mvssav[256 + i] = mvbody[i];
        mvssav[320 + i] = mvcbl[i];
        mvssav[384 + i] = (long)mvbteth[i];   // the pointer column: (long),
        mvssav[448 + i] = mvbflag[i];
        mvssav[512 + i] = mvrgen[i];   // F1/F5: the new columns ride the
        mvssav[576 + i] = mvblp[i];    // shadow too (the re-entry rebinds)
        i = i + 1;
      }
      mvsnav = mvn;
      mv_secondwalk = 1;
      chk_depth = chk_depth + 1;
      check_stmts(nd->b);               // moves, re-owns and joins run for
      chk_depth = chk_depth - 1;        // real: on the shadow only
      mv_secondwalk = 0;
      i = 0;
      while (i < 64) {                  // restore: what the first walk left
        mvstate[i] = mvssav[i];         // stands below the loop; entries the
        mvline[i] = mvssav[64 + i];     // walk appended are dropped with mvn
        mvesc[i] = mvssav[128 + i];
        mvdep[i] = mvssav[192 + i];     // (they would be duplicates anyway)
        mvbody[i] = mvssav[256 + i];
        mvcbl[i] = mvssav[320 + i];
        mvbteth[i] = (char *)mvssav[384 + i];   // whole pointer back: the
        mvbflag[i] = mvssav[448 + i];           // F1/F5 columns the save
        mvrgen[i] = mvssav[512 + i];            // took but never restored
        mvblp[i] = mvssav[576 + i];
        i = i + 1;
      }
      mvn = mvsnav;
    }
    return 0;
  }
  if (nd->kind == NBreak || nd->kind == NCont) {
    if (!chk_depth) {
      if (nd->kind == NBreak) return kerr(nd->line, "break outside loop");
      return kerr(nd->line, "continue outside loop");
    }
    if (chk_loop) {                     // the sticky mark of the loop rule
      i = 0;                            // above: this break/continue leaves
      while (i < mvn) {                 // the pass with what it moved here,
        if (mvstate[i] == MOVED) mvesc[i] = 1;
        i = i + 1;
      }
    }
    return 0;
  }
  if (nd->kind == NRet) {
    f = chkfn;                                // the phase 8 return law: the
    if (!nd->a) {                             // declared type is the contract
      if (f->ret == RETUnit) return 0;        // return; is legal only where no
      return kerr(nd->line, "this fn returns a value - return one");   // -> was
    }                                         // written (the old default): the
    if (f->ret == RETStruct)                  // Task 2 (phase 8): the value
      return check_ret_struct(nd, f);         // return law, the family the
                                              // declared -> Point reads back.
    if (f->ret == RETBuf)                     // phase 9: the returned Buf's law
      return check_ret_buf(nd, f);            // (laws 3-5), the same family at
                                              // the -> buf signature.
    if (f->ret == RETBorrow) {
      if (nd->a->kind != NBorrow) {      // law 2's ADVICE MUST BE FOLLOWABLE
        if (f->retmut)                   // (fix round, executed): the early
          return kerr(nd->line, "this fn returns a writable borrow - return"   // sentence
                                " &mut name");     // predates the flavour flip
        return kerr(nd->line, "this fn returns a borrow - return &name");      // and told a `-> &mut`
      }                                  // fn the SHARED arrow's advice -
                                         // obeying it met the writable
                                         // sentence one step later. Every
                                         // sentence names its own arrow.
      if (f->retmut && !nd->a->val)              // phase 15 law 2, the SYMMETRIC
        return kerr(nd->line, "this fn returns a writable borrow - return"
                              " &mut name");     // spelling law: the arrow speaks
      if (!f->retmut && nd->a->val)              // first and the sigil must match
        return kerr(nd->line, "this fn returns a read-only borrow - return"
                              " &name");         // it BOTH ways (the leniency that
                                                 // stays: a &mut param's &name
                                                 // under -> & is a shared view of
                                                 // a writable referent, so only a
                                                 // &mut under -> & is refused)
      sv = chk_arg;                           // a return is the other place a
      chk_arg = 1;                            // borrow may stand (law 3): the
      i = check_expr(nd->a);                  // position rule reads the flag,
      chk_arg = sv;                           // the law below is the escape one
      if (i) return 1;
      s = nd->a->sym;
      if (!s->isparam && !s->isstatic)        // only a binding that outlives
        return kerr(nd->line, "cannot return a borrow: the region ends before the"
                              " caller sees it");                       // the
      d = s->sdef;                            // call may travel: a parameter
      if (nd->a->a) d = place_sdef(nd->a->a); // or a global, never a name the
      if (!f->retstruct) {                    // -> &buf (phase 11): the word
        if (d) ok = 0;                        // that travels is a Buf's header
        else ok = s->kind == KBuf || s->kind == KBufOwn;   // ADDRESS, so a Buf
        if (nd->a->a && is_buf_place(nd->a->a)) ok = 1;    // name or a Buf field
        if (!ok) {                            // lends it and nothing else; the
          strcpy(w1, "a Buf");                // escape law above already judged
          if (nd->a->a) {                     // where it came from.
            if (nd->a->a->kind == NDot && nd->a->a->field)
              place_name(w3, nd->a->a);
            else strcpy(w3, nd->a->a->s);
            arg_word(w2, nd->a->a);
          } else {
            strcpy(w3, nd->a->s);             // the bare &name: the name itself
            arg_word(w2, nd->a);              // lends it, and its word answers
          }                                   // (a struct says its struct)
          sprintf(m, "return &%s: wants %s, this is %s", w3, w1, w2);
          return kerr(nd->line, m);
        }
      } else if (d != f->retstruct) {         // the same SDef is the same shape,
        sprintf(w1, "a %s", f->retstruct->name);      // so identity judges the
        if (d) sprintf(w2, "a %s", d->name);          // fit too. Task 3 names
        else if (nd->a->a && is_buf_place(nd->a->a))  // the place as written:
          strcpy(w2, "a Buf");                // `return &o.q` said only `&o`
        else arg_word(w2, nd->a);             // while blaming a Q - and a Buf
        if (nd->a->a) place_name(w3, nd->a->a);       // field answers "a Buf",
        else strcpy(w3, nd->a->s);            // not its root's struct word:
        sprintf(m, "return &%s: wants %s, this is %s",   // `return &p.b;` at
                w3, w1, w2);                  // -> &P wants a P, this is a Buf
        return kerr(nd->line, m);             // (phase 11's honest word)
      }                                       // so identity judges the fit too.
      if (!nd->a->a && mv_dead_field(nd->a->s, fk, &fl)) {   // law 6: a borrowed
        sprintf(m, "'%s' cannot travel: field '%s' was moved (line %d)",   // whole name
                nd->a->s, fk, fl);            // is still a whole value - a dead
        return kerr(nd->line, m);             // door grounds it, &-form too
      }
      borret = 1;                             // the whole-fn law's witness
      return 0;
    }
    if (nd->a->kind == NBorrow)               // -> int, -> byte or no ->: the
      return kerr(nd->line, "cannot return a borrow: the region ends before the"
                            " caller sees it");  // honest reason, not the
    if (is_compound_name(nd->a))              // position rule's wording.
      return ret_compound(nd->line, nd->a->sym->kind, f->ret);   // named here:
    chk_arg = 0;                            // the move rule would speak of a
    check_expr(nd->a);                      // move about a type error
    if (nd->a->tk != KScalar)
      return ret_compound(nd->line, nd->a->tk, f->ret);
    if (f->ret == RETByte && !(nd->a->kind == NInt && nd->a->val >= 0
        && nd->a->val <= 255))              // -> byte stores a const or an
      return kerr(nd->line, "the byte range is 0-255");   // in-range literal (a
    return 0;                               // KConst folds to a literal by
  }                                         // now); a runtime value cannot be
                                            // shown to be a byte, and a
                                            // negative literal is out of
                                            // range (law 2's range wording)
  return 0;
}

// law 2's answer for a compound at a scalar return, and law 4's for a scalar or
// wrong compound at a struct return. ret tells which kind the fn declared: at
// RETStruct the wanted word is the struct's own name (the family read backwards:
// "cannot return this as Point").
int ret_wrong(int ln, struct SDef *want) {
  char m[NAMEMAX + 64];
  sprintf(m, "cannot return this as %s", want->name);
  return kerr(ln, m);
}

// law 4's named return (return name; / return place; at -> Point): the copy's
// SOURCE belongs to this call or it cannot travel. The walk descends the read
// path (the field reads' chain, mirrored) to the root name and the ownership
// law answers: an owned local or an owned struct parameter moves; a borrow —
// the borrowed parameter or a re-borrowed place — refuses with law 4's own
// wording, a static with the move family's, and a terminal whose struct is not
// the declared one with the wants family. A legal named return POISONS the root
// exactly as a move poisons: mv_move with THIS line as the mover, so the loop
// rule's body-mark and the break/continue escape stickiness follow
// automatically (mv_move rides chk_loop). An ELEMENT's root is an array: arrays
// never join the mv table (the let's rule), so mv_move answers that case quietly
// and a returned element poisons nothing — the array itself never moves.
int ret_value(struct Node *nd, struct Fn *f) {
  char m[PLACESMAX + NAMEMAX + 128];   // law 5 (phase 28): the travel sentence
  char w1[PLACESMAX + 128];            // names a root AND a dead-field place
  char w2[NAMEMAX + 16];
  struct Node *p;
  struct Sym *s;
  struct SDef *d;
  int i;
  p = nd->a;
  while (p && p->kind != NVar) p = p->a;      // the read walk's descent, mirrored
  s = p ? p->sym : 0;
  if (!s) return ret_wrong(nd->line, f->retstruct);   // (the walk spoke already)
  if (is_ref_param(s) || s->kind == KStructB) {       // a borrow does not move
    sprintf(m, "cannot return a borrow as %s - return an owned name",
            f->retstruct->name);
    return kerr(nd->line, m);
  }
  if (s->isstatic) {
    sprintf(m, "cannot move '%s': static values do not move", s->name);
    return kerr(nd->line, m);
  }
  d = place_sdef(nd->a);                        // the terminal's struct (identity
  if (nd->a->kind == NVar && s->kind == KStruct && s->sdef)   // judges the fit, the
    d = s->sdef;                                // borrow law's rule already)
  if (!d || d != f->retstruct) {
    sprintf(w1, "a %s", f->retstruct->name);
    if (d) sprintf(w2, "a %s", d->name);
    else arg_word(w2, nd->a);
    sprintf(m, "return wants %s, this is %s", w1, w2);
    return kerr(nd->line, m);
  }
  if (mv_dead_field(s->name, w1, &i)) {         // law 6: a struct with a dead
    sprintf(m, "'%s' cannot travel: field '%s' was moved (line %d)",   // field door is no
            s->name, w1, i);                    // longer a whole value - it
    return kerr(nd->line, m);                   // cannot move into the caller's
  }                                             // words either (a returned
  if (mv_use(nd, s)) return 1;                  // place's ROOT answers: the door
  mv_move(s, nd->line);                         // itself already spoke on the
  return 0;                                     // walk, the hole travels hidden)
}

// The whole value-return law for -> Point (law 4 read for the value case). Four
// shapes answer, each with its own family, and ONE mistake speaks once:
//   NBorrow            - law 4's own words, at a signature that can now carry a
//                        value: the borrow still dies with the callee.
//   NStructNew         - a fresh literal builds INTO the caller's destination
//                        (chk_litfresh lets check_struct_lit accept its words);
//                        the struct must be the declared one.
//   a call             - the forward: same-struct -> Point fns pass the parked
//                        destination straight along (law 1's second sentence);
//                        a different struct answers with the wants family, any
//                        other kind with law 2's.
//   name or place      - the ownership law over the walked path (ret_value): an
//                        owned local or owned parameter moves (and poisons), a
//                        borrow refuses, a static refuses, a foreign struct
//                        answers with the wants family, an array has no word
//                        (the plan's wording), and anything else is law 2's.
static int check_ret_struct(struct Node *nd, struct Fn *f) {
  char m[2 * NAMEMAX + 128];    // law 5 (phase 28): "wants X, this is Y"
                                // spells TWO struct names
  struct Node *e;
  struct SDef *d;
  struct Fn *g;
  int i;
  int saved;
  int lf;
  e = nd->a;
  saved = chk_arg;
  chk_arg = 1;                        // a return is not an argument position: a
                                      // borrow may STAND here (the law below is
                                      // the escape one, and it speaks by shape)
  if (e->kind == NBorrow) {
    chk_arg = saved;
    sprintf(m, "cannot return a borrow as %s - return an owned name",
            f->retstruct->name);
    return kerr(nd->line, m);
  }
  if (e->kind == NStructNew) {
    d = def_find(e->s);
    if (!d || d != f->retstruct) {
      chk_arg = saved;
      sprintf(m, "return wants %s, this is %s", f->retstruct->name,
              d ? d->name : e->s);
      return kerr(nd->line, m);
    }
    lf = chk_litfresh;
    chk_litfresh = 1;                 // the literal's words build into the
    i = check_expr(e);                // destination: fresh values, the same
    chk_litfresh = lf;               // story as the let's fresh build
    chk_arg = saved;
    return i;
  }
  if (sret_call(e)) {
    g = fn_find(e->s);
    if (!g || g->ret != RETStruct || g->retstruct != f->retstruct) {
      chk_arg = saved;
      if (g && g->ret == RETStruct && g->retstruct) {
        sprintf(m, "return wants %s, this returns %s", f->retstruct->name,
                g->retstruct->name);
        return kerr(nd->line, m);
      }
      return ret_wrong(nd->line, f->retstruct);
    }
    i = check_expr(e);                // the destination rides along; nothing
    chk_arg = saved;                  // moves, nothing poisons
    return i;
  }
  if (is_arr_name(e)) {
    chk_arg = saved;
    return kerr(nd->line, "no array return - pass a Buf or a struct");
  }
  i = check_expr(e);                  // the CHECK arms stamp what the
  chk_arg = saved;                    // adjudication reads (the NDot arm's
  if (i) return i;                    // field Sym is the one place_sdef
                                      // follows), so the walk runs FIRST - the
                                      // ret_value path below shows the intent
  d = 0;
  if (e->kind == NVar && e->sym) {
    if (e->sym->kind != KStruct && e->sym->kind != KStructB) {
      return ret_wrong(nd->line, f->retstruct);   // a scalar, a string, a Buf
    }
  } else if (e->kind == NDot || e->kind == NIndex) {
    d = place_sdef(e);                // the terminal's struct, read down the
    if (!d) {                         // path (p.g.f / a[i])
      return ret_wrong(nd->line, f->retstruct);   // a scalar or borrowed-scalar
    }                                                 // terminal
    if (d != f->retstruct) {
      sprintf(m, "return wants %s, this is %s", f->retstruct->name, d->name);
      return kerr(nd->line, m);
    }
  } else {
    return ret_wrong(nd->line, f->retstruct);     // arithmetic, a literal, a
  }                                               // call of another kind: law 2
  return ret_value(nd, f);            // the ownership law, and the poison
}

// The whole return law for -> buf (phase 9 laws 3-5), the struct family read
// for the Buf: four shapes answer, ONE mistake speaks once, and the ORDER is
// the builder check's - an EXPLICIT isstatic guard first (a static Buf owns its
// program-lifetime block forever and mv_move no-ops silently for a name never
// mv_bind-ed, so the arm must name it), then the borrow, then the honest law-4
// catch-all. A legal named return POISONS the source exactly as a move does
// (mv_move, the return line as the mover, loop stickiness riding along): a Buf
// never copies, so the return IS a move.
static int check_ret_buf(struct Node *nd, struct Fn *f) {
  char m[NAMEMAX + 64];
  char pk[PLACESMAX + 128];     // law 5 (phase 28): the returned place, spelled
  struct Node *e;
  struct Node *rn;
  struct Sym *s;
  struct Sym *rs;
  struct Fn *g;
  int saved;
  int i;
  e = nd->a;
  saved = chk_arg;
  chk_arg = 1;                        // a return is not an argument position: a
  if (e->kind == NStr) {              // borrow may stand, and the walk's shape
    chk_arg = saved;                  // laws read the return like the struct's
    if (e->val > 256) {               // law 4's one literal shape: the standard
      sprintf(m, "a string of %d bytes does not fit a Buf", e->val);   // fresh Buf
      return kerr(nd->line, m);       // built at the return point (the let-
    }                                 // literal's law and wording, cap 256)
    bufret = 1;
    return 0;
  }
  if (e->kind == NBorrow) {
    chk_arg = saved;
    return kerr(nd->line, "cannot return a borrow as a Buf - return an owned name");
  }
  g = sret_call(e);
  if (g && g->ret == RETBuf) {        // law 5: the forward rides the same
    i = check_expr(e);                // destination; nothing moves and nothing
    chk_arg = saved;                  // poisons (the inner fn's own returns
    if (i) return i;                  // already poisoned theirs)
    bufret = 1;
    return 0;
  }
  chk_arg = saved;
  if (e->kind == NVar && e->sym && (e->sym->kind == KBuf || e->sym->kind == KBufOwn)) {
    s = e->sym;                       // law 3: a LIVE owned Buf - a let-bound
    if (s->isstatic) {                // KBuf or an owned param - moves here.
      sprintf(m, "cannot move '%s': static values do not move", s->name);
      return kerr(nd->line, m);       // the move family's wording, FIRST
    }
    if (is_ref_param(s))
      return kerr(nd->line, "cannot return a borrow as a Buf - return an owned name");
    if (region_open(nd, s)) return 1; // a name the region closed cannot travel
    if (mv_use(nd, s)) return 1;      // a return after a move is the normal
    mv_move(s, nd->line);             // use-after-move error, and a live name
    bufret = 1;                       // moves HERE (the return line is the
    return 0;                         // mover; the loop rule rides mv_move)
  }
  if (check_expr(e)) return 1;        // the walk still speaks for a bad name,
  if (is_buf_place(e)) {              // return p.b (phase 11 law 2): the field
    rn = e;                           // moves OUT, the same ownership law as
    while (rn && rn->kind != NVar) rn = rn->a;   // a named return - static
    rs = rn ? rn->sym : 0;            // speaks first, a borrowed struct never
    if (rs && rs->isstatic) {         // gives up a field (law 8), and the
      sprintf(m, "cannot move '%s': static values do not move", rn->s);   // walk's
      return kerr(nd->line, m);       // hook already spoke for a dead door
    }
    if (rs && is_ref_param(rs))       // (the once-ness of the message is the
      return split_field(nd->line);   // hook's: the flip re-reads silently)
    place_name(pk, e);
    if (!mv_dead(pk))
      mv_move_place(pk, rs ? rs->name : 0, e->line);   // the return line is
    bufret = 1;                       // the mover, as mv_move makes it for a
    return 0;                         // whole name: the loop rule rides along
  }
  return kerr(nd->line, "this fn returns a Buf - return a Buf name");   // law 4's
}                                     // honest catch-all: scalars, structs,
                                      // arrays, literals-that-are-not-strings,
                                      // a clone, a call of another kind

// one walk, then the stash: every caller (and the contracts) may read the kinds the
// moment this returns, so the fields are set on every path, errors included.
// The position flag belongs to the caller's walk: an arm that clears it for
// its own children must not speak for the next sibling (f(x + 1, &b): the
// arithmetic is not what puts &b out of position), so check_expr restores it.
int check_expr(struct Node *nd) {
  int r;
  int sv;
  if (!nd) return 0;
  sv = chk_arg;
  r = check_expr1(nd);
  chk_arg = sv;
  nd->tk = expr_kind(nd);
  nd->td = expr_depth(nd);
  return r;
}

int check_stmt(struct Node *st) {
  if (!st) return 0;
  if (st->kind == NBlock) return check_stmts(st);        // a spliced nested block
  if (st->kind == NRegion) {                      // the region stack: in-regions and
    if (regchkn >= 64)                            // the escape rules read it
      return kerr(st->line, "more than 64 nested regions");
    if (st->sym && !st->sym->rgen)                // review-fix F1: a region's gener-
      st->sym->rgen = ++reggen;                   // ation is its IDENTITY, stamped
    reggenv[regchkn] = st->sym ? st->sym->rgen : 0;  // once per region node (a loop
    regchk[regchkn] = st->sym;                    // re-entry REOPENS the same iden-
    regchkn = regchkn + 1;                        // tity, so second-walk bindings
    check_stmts(st->a);                           // stamp the same number)
    regchkn = regchkn - 1;
    return 0;
  }
  if (st->kind == NCall && sret_call(st))      // the binding law's last word: a
    return bind_first(st);                      // statement that builds a struct
                                                // and binds nothing drops a value
                                                // on the floor (law 1 refuses it)
  return check_expr(st);
}

// a chain of list cells: statements, or a call's arguments
int check_stmts(struct Node *l) { while (l) { check_stmt(l->a); l = l->b; } return 0; }

// every call in this source. It does not clear nerr: an error parse already reported
// stands, so a program does not get reported twice.
int check_program(void) {
  struct Fn *f;
  struct Sym *p;
  struct Sym *k;
  struct Node *u;
  int nb;
  char m[NAMEMAX + 64];
  k = statlist;                             // a const whose fold stopped on a name
  while (k) {                               // reads the table complete now: a forward
    if (k->kind == KConst && k->pend) {     // use gets its own message at the use's
      u = k->pend;                          // line, and any other stopped name is
      p = stat_find(u->s);                  // still the plain no-such-name it was
      if (p && p->kind == KConst && p->line > u->line) {
        sprintf(m, "'%s' is not defined before this const", u->s);
        kerr(u->line, m);
      }
      else if (late_static(u->s, m)) kerr(u->line, m);   // a fold stopped on a static
      else { sprintf(m, "no such name '%s'", u->s); kerr(u->line, m); }   // declared below
    }
    k = k->next;
  }
  f = fnlist;                             // phase 20: the extern declarations get
  while (f) {                             // their own law before the bodies are
    if (f->isextern && builtin_num(f->name) >= 0) {   // walked: an extern may not
      sprintf(m, "redefinition of a builtin %s", f->name);   // name a builtin - the
      kerr(f->line, m);                   // call path answers builtins first, so
    }                                     // such a declaration could never speak.
    f = f->next;                          // A fn-name clash (extern twice, or
  }                                       // extern beside a defined or a prelude
                                          // fn) is refused where it is declared:
  f = fnlist;                             // parse_program walks fn_find/stat_find
  while (f) {                             // before it files any fn, extern or
    if (!f->isextern && !strcmp(f->name, "main")) mainseen = 1;   // not.
    mvn = 0;                                // move state never crosses a function
    regchkn = 0;                            // F1: neither does the region stack
    reggen = 0;                             // or the generation counter
    chk_ifn = 0;
    chk_top = 0;
    chk_loop = 0;
    mvsp = 0;
    mvessp = 0;                         // per-function resets (belt and braces)
    mv_secondwalk = 0;
    nb = nerr;                              // the fn law below reports only what
    chkfn = f;                              // the body's own walk left unspoken:
    borret = 0;                             // a program does not get reported
    bufret = 0;                             // twice (an unaddressed return from
    p = f->params;                          // a -> &T fn already said its piece,
    while (p) {                             // and a -> buf fn's witness is law 2)
      if (p->kind == KBufOwn || p->kind == KStruct) mv_bind(p->name, 0, 1);
      p = p->next;                          // boundary: an owned parameter joins
    }                                       // the callee's table live, at depth 0
    check_stmts(f->body);                   // a loop's re-entry skip is per-body (nb)
    if (f->ret == RETBorrow && !f->isextern && !borret && nerr == nb)
      kerr(f->line, "this fn returns a borrow - return one");
    if (f->ret == RETBuf && !f->isextern && !bufret && nerr == nb)  // law 2's witness: a -> buf
      kerr(f->line, "this fn returns a Buf - return one");   // fn that returned
    p = f->params;                      // phase 23 Task 2: the static escape
    while (p) {                         // facts land after the body walk (a
      if (p->kind != KScalar) p->esc = 1;   // compound slot is refused the
      p = p->next;                      // @prom channel; kinds are final now,
    }                                   // and the walk's B/S/M and &name tags
    p = f->locals;                      // rode their own arms below
    while (p) {
      if (p->kind != KScalar) p->esc = 1;
      p = p->next;
    }
    f = f->next;
  }
  return nerr;
}

// ld's entry is the symbol main, so the program needs one: the driver calls this after
// every source, because only the program as a whole has to have it.
int check_main(void) {
  if (!mainseen) kerr(1, "no main function in this program");
  return nerr;
}

// the -c refusals (phase 20): a library member may not ALLOCATE FOR ITSELF.
// One walk of the user source's own AST names every refused face: a region
// block, a Buf-creating declaration (an NBufNew expression and a file-scope
// buf static - the prelude's own statics sit before main.c's libboundary
// and never speak), and the pool/reserve pseudo-builtins. push onto a
// CALLER-OWNED Buf is deliberately NOT here: its growth rides the app
// image's pool through the architectural DCUR/DGROW cursor words, which is
// the caller's own payment - argz lifts verbatim (the spec's non-goal).
// The driver skips check_main in this mode: the member defines a library,
// not a program, and ld's existing undefined-symbol refusal is what later
// proves the app image really has its entry.
// Naming a PRELUDE static (pnum, wscratch) is refused too: -c would give the
// member a private copy in its own .data (the mark walk marks a named static
// used and stat_compact lays it down), silently diverging from the one-image-
// one-prelude model where those scratch bufs are the app's. The library's
// legal face is the prelude FNS, the kargc/kargv symbols and its own code
// and data.
char *liballocmsg = "a library may not allocate: no region blocks and no buf declarations";
char *libpoolmsg = "a library may not allocate: pool and reserve are refused";
char *libstaticmsg = "a library may not name the prelude's statics: the app image owns them";

int prelude_stat(struct Sym *s) {   // is this static one of the prelude's
  struct Sym *p;                    // (the statlist run from the head to
  if (!libboundary) return 0;       // main.c's libboundary, inclusive)?
  p = statlist;
  while (p) {
    if (p == s) return 1;
    if (p == libboundary) return 0;
    p = p->next;
  }
  return 0;
}

int libscan(struct Node *nd) {
  if (!nd) return 0;
  if (nd->kind == NRegion || nd->kind == NBufNew) kerr(nd->line, liballocmsg);
  if (nd->kind == NCall && (builtin_num(nd->s) == 202 || builtin_num(nd->s) == 203))
    kerr(nd->line, libpoolmsg);     // pool (202) and reserve (203): the ids
                                    // come from main.c's builtins string -
                                    // an insert there shifts them, and this
                                    // refusal silently shifts with them
  if (nd->sym && nd->sym->isstatic && !nd->sym->isconst && prelude_stat(nd->sym))
    kerr(nd->line, libstaticmsg);   // a node naming the app's scratch: the
  libscan(nd->a);                   // mark walk's isstatic shape (a KConst
  libscan(nd->b);                   // folds to a literal and stays legal)
  libscan(nd->c);
  return 0;
}

int check_library(void) {
  struct Fn *f; struct Sym *s;
  f = fnlist;                             // this source's own fns only (the
  while (f) { libscan(f->body); f = f->next; }   // prelude's bodies reach the
  s = libboundary ? libboundary->next : statlist;   // checker as CALLS, never
  while (s) {                             // as this object's allocations: a
    if (s->kind == KBuf) kerr(1, liballocmsg);   // file-scope buf is the one
    s = s->next;                          // declaration with no body to
  }                                       // name it from (kerr line 1 = the
  return nerr;                            // file, check_main's precedent)
}
