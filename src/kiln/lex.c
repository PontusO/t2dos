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

// one token. '#' starts a comment that runs to the end of the line, which is what
// makes a case file's '## expect:' header read as a comment. An unknown character
// leaves tok = TBad and is skipped, so the parser can carry on reporting; '&' and '|'
// are unknown until borrows arrive with their own tokens in a later phase.
int lex(void) {
  int c; int i; int n; int v; int h; int sat; char *was;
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

  // a number: decimal. A literal past int's range saturates rather than wrapping:
  // the check pass reads an array count from it, and a wrapped count would defeat
  // both the pool bound and the bounds check (kiln's own ints do not saturate).
  // The guard waits for the digit that would pass INT_MAX, so every literal that
  // fits int keeps its value. Saturation is flagged, not compared: the sentinel
  // 200000000 is itself a legal accumulator ("2000000000" passes through it).
  if (c >= '0' && c <= '9') {
    v = 0; sat = 0;
    while (c >= '0' && c <= '9') {
      if (sat || v > 214748364 || (v == 214748364 && c > '7')) { sat = 1; }
      else { v = v * 10 + (c - '0'); }
      srcp = srcp + 1; c = *srcp & 255;
    }
    if (sat) { v = 200000000; }
    num = v;
    tok = TInt;
    return tok;
  }

  // a name, or a keyword
  if (id_start(c)) {
    i = 0;
    while (id_char(*srcp & 255)) {
      if (i < NAMEMAX - 1) { name[i] = *srcp; i = i + 1; }
      srcp = srcp + 1;
    }
    name[i] = 0;
    tok = kw_tok(name);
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
      if (n < STRMAX - 1) str[n] = c;
      n = n + 1;
      if (srcp == was) srcp = srcp + 1;             // a plain byte: take it now
    }
    if (*srcp != '"') { str[0] = 0; slen = 0; tok = TBad; return tok; }
    srcp = srcp + 1;
    if (n > STRMAX - 1) n = STRMAX - 1;
    str[n] = 0;
    slen = n;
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
