// lex.c - the lexer. lex() reads the next token into tok (its line in tkline), a
// number's value in num, an identifier in name, a string literal's bytes in str and
// their count in slen. line counts the source lines; lex owns it, so it is the only
// place that has to know what a newline is.

#include "kiln.h"

// the keywords; every other word is an identifier. Type names are identifiers too, so
// a return type needs no token of its own (see parse_program).
int kw_tok(char *w) {
  if (!strcmp(w, "let")) return TLet;
  if (!strcmp(w, "if")) return TIf;
  if (!strcmp(w, "else")) return TElse;
  if (!strcmp(w, "while")) return TWhile;
  if (!strcmp(w, "break")) return TBreak;
  if (!strcmp(w, "continue")) return TContinue;
  if (!strcmp(w, "return")) return TReturn;
  if (!strcmp(w, "fn")) return TFn;
  if (!strcmp(w, "byte")) return TByte;
  if (!strcmp(w, "region")) return TRegion;
  if (!strcmp(w, "in")) return TIn;
  return TId;
}

int id_start(int c) { return c == '_' || (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z'); }
int id_char(int c) { return id_start(c) || (c >= '0' && c <= '9'); }

int hex_val(int c) {
  if (c >= '0' && c <= '9') return c - '0';
  if (c >= 'a' && c <= 'f') return c - 'a' + 10;
  if (c >= 'A' && c <= 'F') return c - 'A' + 10;
  return -1;
}

// a token as it reads in an error line
char *tok_name(int t) {
  if (t == TEOF) return "the end of the file";
  if (t == TInt) return "a number";
  if (t == TStr) return "a string";
  if (t == TId) return "a name";
  if (t == TLBrace) return "'{'";
  if (t == TRBrace) return "'}'";
  if (t == TLParen) return "'('";
  if (t == TRParen) return "')'";
  if (t == TLBrack) return "'['";
  if (t == TRBrack) return "']'";
  if (t == TComma) return "','";
  if (t == TSemi) return "';'";
  if (t == TDot) return "'.'";
  if (t == TAssign) return "'='";
  if (t == TLet) return "'let'";
  if (t == TFn) return "'fn'";
  if (t == TReturn) return "'return'";
  if (t == TIf) return "'if'";
  if (t == TElse) return "'else'";
  if (t == TWhile) return "'while'";
  if (t == TBreak) return "'break'";
  if (t == TContinue) return "'continue'";
  if (t == TByte) return "'byte'";
  if (t == TRegion) return "'region'";
  if (t == TIn) return "'in'";
  if (t == TRef) return "'&'";
  if (t == TBad) return "an unknown character";
  return "an operator";
}

// the INT_MIN idiom: a digit span past INT_MAX is accepted only when it spells
// exactly "2147483648" - the usual way to write the most negative int, whose
// positive form has no place to live. "02147483648" and "21474836480" spell
// other numbers and refuse.
int is_intmin(char *d, char *end) {
  char *lit; int i;
  lit = "2147483648";
  i = 0;
  while (i < 10) {
    if (d == end) return 0;                       // fewer digits than the idiom
    if (*d != lit[i]) return 0;
    d = d + 1; i = i + 1;
  }
  if (d != end) return 0;                         // more digits than the idiom
  return 1;
}

// one token. '#' starts a comment that runs to the end of the line, which is what
// makes a case file's '## expect:' header read as a comment. An unknown character
// leaves tok = TBad and is skipped, so the parser can carry on reporting; '&' and '|'
// are unknown until borrows arrive with their own tokens in a later phase.
int lex(void) {
  int c; int i; int n; int v; int h; int sat; char *was; char *digits;
  numbad = 0; strbad = 0; idbad = 0;              // the flags describe only the
                                                  // token about to be read: a stale
                                                  // one can never ride a later token
  while (1) {
    c = *srcp & 255;
    if (c == 0) break;
    if (c == '\n') { line = line + 1; srcp = srcp + 1; continue; }
    if (c == ' ' || c == '\t' || c == '\r') { srcp = srcp + 1; continue; }
    if (c == '#') { while (*srcp != 0 && *srcp != '\n') srcp = srcp + 1; continue; }
    break;
  }
  tkline = line;                              // the line the token starts on, after the
                                              // blanks and comments above it
  c = *srcp & 255;
  if (c == 0) { tok = TEOF; return tok; }

  // a number: decimal. A literal past int's range is refused, not wrapped and no
  // longer saturated: the check pass reads an array count from it, and a bad count
  // would defeat both the pool bound and the bounds check (kiln's own ints do not
  // saturate). Law 1 (phase 28): the lexer flags it (numbad) and the parser
  // refuses before anything reads the value, so an impossible count cannot reach
  // the pool at all. The one literal past INT_MAX that is accepted is the digit
  // text 2147483648 alone: it reads as INT_MIN (see is_intmin).
  if (c >= '0' && c <= '9') {
    v = 0; sat = 0;
    digits = srcp;                                // the literal's first digit
    while (c >= '0' && c <= '9') {
      if (sat || v > 214748364 || (v == 214748364 && c > '7')) { sat = 1; }
      else { v = v * 10 + (c - '0'); }
      srcp = srcp + 1; c = *srcp & 255;
    }
    if (sat) {
      if (is_intmin(digits, srcp)) { v = -2147483647 - 1; }
      else { numbad = 1; }                        // the token stays TInt with a
    }                                             // meaningless value: the parser
    num = v;                                      // refuses it before reading num
    tok = TInt;
    return tok;
  }

  // a name, or a keyword
  if (id_start(c)) {
    i = 0;
    while (id_char(*srcp & 255)) {
      if (i < NAMEMAX - 1) { name[i] = *srcp; i = i + 1; }
      else idbad = 1;                            // refuse, never truncate to a collision
      srcp = srcp + 1;
    }
    name[i] = 0;
    if (idbad) tok = TBad;
    else tok = kw_tok(name);
    return tok;
  }

  // a string literal: the bytes between the quotes, with \n \t \r \0 \\ \" and \xNN.
  // Anything else is kept byte for byte (a literal is a byte string, not text).
  if (c == '"') {
    srcp = srcp + 1;
    n = 0;
    while (*srcp != 0 && *srcp != '"') {
      was = srcp;                                   // a plain byte is taken below,
      c = *srcp & 255;                              // an escape advances srcp itself
      if (c == '\n') line = line + 1;          // an unterminated literal ends here
      if (c == '\\') {
        srcp = srcp + 1;
        c = *srcp & 255;
        srcp = srcp + 1;
        if (c == 'n') c = '\n';
        else if (c == 't') c = '\t';
        else if (c == 'r') c = '\r';
        else if (c == '0') c = 0;
        else if (c == 'x') {
          v = 0;                                          // \xNN: exactly two hex
          h = hex_val(*srcp & 255);                       // digits, no more, so
          if (h >= 0) {                                   // "\x1bc" is ESC then 'c'
            v = h;
            srcp = srcp + 1;
            h = hex_val(*srcp & 255);
            if (h >= 0) { v = v * 16 + h; srcp = srcp + 1; }
          }
          c = v;
        }
      }
      if (n < STRMAX - 1) str[n] = c;                // up to the cap the bytes are
      else strbad = 1;                            // kept; one past it is law 4's lie,
      n = n + 1;                                  // told as strbad for the parser to
                                                  // refuse. The scan runs on to the
                                                  // closing quote so the rest of the
                                                  // file still lexes
      if (srcp == was) srcp = srcp + 1;             // a plain byte: take it now
    }
    if (*srcp != '"') { str[0] = 0; slen = 0; tok = TBad; return tok; }
    srcp = srcp + 1;
    if (n > STRMAX - 1) n = STRMAX - 1;           // bounds the terminating NUL's
    str[n] = 0;                                   // write only: an over-long literal
    slen = n;                                     // is told by strbad, not hushed
    tok = TStr;
    return tok;
  }

  // punctuation; the second character of a two character operator is taken here
  srcp = srcp + 1;
  if (c == '{') tok = TLBrace;
  else if (c == '}') tok = TRBrace;
  else if (c == '(') tok = TLParen;
  else if (c == ')') tok = TRParen;
  else if (c == '[') tok = TLBrack;
  else if (c == ']') tok = TRBrack;
  else if (c == ',') tok = TComma;
  else if (c == ';') tok = TSemi;
  else if (c == '.') tok = TDot;                // field access: p.x
  else if (c == '+') tok = TPlus;
  else if (c == '-') tok = TMinus;
  else if (c == '*') tok = TMul;
  else if (c == '/') tok = TDiv;
  else if (c == '%') tok = TPercent;
  else if (c == '=') { if (*srcp == '=') { srcp = srcp + 1; tok = TEq; } else tok = TAssign; }
  else if (c == '!') { if (*srcp == '=') { srcp = srcp + 1; tok = TNe; } else tok = TNot; }
  else if (c == '<') { if (*srcp == '<') { srcp = srcp + 1; tok = TShl; } else if (*srcp == '=') { srcp = srcp + 1; tok = TLe; } else tok = TLt; }
  else if (c == '>') { if (*srcp == '>') { srcp = srcp + 1; tok = TShr; } else if (*srcp == '=') { srcp = srcp + 1; tok = TGe; } else tok = TGt; }
  else if (c == '&') { if (*srcp == '&') { srcp = srcp + 1; tok = TAnd; } else tok = TRef; }
  else if (c == '|') { if (*srcp == '|') { srcp = srcp + 1; tok = TOr; } else tok = TBitOr; }
  else if (c == '^') tok = TBitXor;
  else if (c == '~') tok = TBitNot;
  else tok = TBad;
  return tok;
}
