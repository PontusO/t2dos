#!/usr/bin/env python3
"""Drive the T2DOS shell on the board over its serial console.

CLI:
  board.py put LOCAL REMOTE
  board.py run 'COMMAND' [WAIT_SECONDS]
  board.py run --raw 'COMMAND' [WAIT_SECONDS]  print the raw output bytes: only the echo, prompt
                                               and exit line are stripped, nothing else filtered
  board.py fetch REMOTE LOCAL
  board.py expect TEST.c [CCFLAGS]   compare the board's run with gcc's (expect_gcc); a float
                                     test gets gcc -fsingle-precision-constant
Port: $T2DOS_PORT, else the first /dev/serial/by-id/ entry of an iLabs RP2350 board (CPico 2350 or
Challenger 2350).
"""
import difflib
import glob
import os
import re
import subprocess
import sys
import time

import serial

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PROMPT_RE = re.compile(r'^\S*> ?$')
EXIT_RE = re.compile(r'^\[exit -?\d+, \d+ ms\]$')
EXIT_B = re.compile(rb'\[exit -?\d+, \d+ ms\]\r?\n?\Z')  # run_raw: the exit line, glued or own-line
HEX_RE = re.compile(r'^([0-9a-f]{6})  ((?:[0-9a-f]{2} ?)+)')


class BoardError(Exception):
    pass


def find_port():
    p = os.environ.get('T2DOS_PORT')
    if p:
        return p
    m = sorted(glob.glob('/dev/serial/by-id/*iLabs_CPico_2350*') + glob.glob('/dev/serial/by-id/*iLabs_Challenger_2350*'))
    if not m:
        raise BoardError('no board found: set T2DOS_PORT or plug in a CPico 2350 or Challenger 2350')
    return m[0]


class Board:
    def __init__(self, port=None):
        self.port = port or find_port()
        try:
            self.s = serial.Serial(self.port, 115200, timeout=0.05, write_timeout=5, exclusive=True)
        except serial.SerialException as e:
            msg = str(e)
            if 'lock' in msg or 'busy' in msg.lower() or 'Resource temporarily' in msg:
                raise BoardError('port busy: %s is in use by another process (%s)' % (self.port, msg))
            raise BoardError('cannot open %s: %s' % (self.port, msg))

    def _write(self, data):
        try:
            self.s.write(data)  # bounded by write_timeout; no flush (tcdrain has no timeout)
        except serial.SerialTimeoutException:
            raise BoardError('write timeout: the board has hung, reset it')

    def _read(self, wait=3.0, quiet=0.3, until_prompt=False):
        """Read until quiet seconds pass with no new bytes, or wait seconds total.
        With until_prompt, quiet only counts once the output ends in a shell prompt."""
        buf = b''
        start = time.time()
        last = start
        while True:
            d = self.s.read(65536)
            now = time.time()
            if d:
                buf += d
                last = now
            if now - last >= quiet and now - start >= 0.1:
                if not until_prompt or PROMPT_RE.match(buf.replace(b'\r', b'\n').split(b'\n')[-1].decode('latin-1')):
                    break
            if now - start >= wait:
                break
        return buf

    def put(self, local, remote):
        data = local if isinstance(local, bytes) else open(local, 'rb').read()
        self.s.reset_input_buffer()
        self._write(b'put %s %d\r' % (remote.encode(), len(data)))
        # send the bytes only once put.bin is receiving: if the command was missed, the shell
        # would read the file as typed commands (and make files with junk names)
        want = b'receiving %d bytes' % len(data)
        ok = b'ok, %d bytes' % len(data)   # a 0-byte put answers want and ok in one flush:
        got = b''; t0 = time.time()        # accept ok seen early, or the wait below hangs
        while want not in got and ok not in got and time.time() - t0 < 5.0:
            got += self.s.read(4096)
        if want not in got and ok not in got:
            raise BoardError('put %s: the board did not start receiving (got %r); nothing was sent' % (remote, got[-120:]))
        for i in range(0, len(data), 512):
            self._write(data[i:i + 512])
            time.sleep(0.01)
        out = self._read(5.0, 0.5).decode('latin-1')
        # the answer can come split over the two reads ("o" then "k, 0 bytes"): look at both together
        if ok.decode() not in got.decode('latin-1') + out:
            raise BoardError('put %s failed: %r' % (remote, out[-200:]))

    def run(self, cmd, wait=3.0):
        """Run a shell command; return output lines without echo, prompt and exit line.
        Raises BoardError if the echoed command and a final prompt do not come back."""
        self.s.reset_input_buffer()
        self._write(cmd.encode() + b'\r')
        raw = self._read(wait, 0.3, True).decode('latin-1')
        lines = [l.rstrip() for l in raw.replace('\r\n', '\n').replace('\r', '\n').split('\n')]
        if not lines or not lines[0].strip().endswith(cmd.strip()) or not PROMPT_RE.match(lines[-1]):
            raise BoardError('no answer from the board: it may have hung, reset it (got %r)' % raw[-120:])
        out = []
        for l in lines[1:]:
            if PROMPT_RE.match(l) or EXIT_RE.match(l):
                continue
            out.append(l)
        while out and not out[-1]:
            out.pop()
        return out

    def run_raw(self, cmd, wait=15.0, quiet=0.5):
        """Run a shell command; return the program's output as raw bytes.

        Reads with the same quiet/prompt logic as run(), but strips ONLY the
        echoed command line and the trailing prompt and [exit N, T ms] line:
        the interior bytes come back exactly as the console sent them - CRLFs,
        escape bytes and all, no folding, no line splits (run()'s filtering
        hides the console's LF->CRLF cook; this shows it). The prompt is
        located by the current directory, asked with pwd first, so it is also
        found when glued: when a program's output does not end in a newline,
        sh glues the [exit line and the prompt straight onto the last byte
        written - termprog's trailing '4' followed directly by the prompt is
        that case, expected prompt-adjacent content, not a truncated capture.
        Raises BoardError if the echoed command or the prompt is missing."""
        self.s.reset_input_buffer()
        self._write(b'pwd\r')
        cwd = None
        for l in self._read(3.0, 0.3, True).replace(b'\r', b'\n').split(b'\n')[1:]:
            l = l.strip()
            if l.startswith(b'/'):
                cwd = l
                break
        if cwd is None:
            raise BoardError('run_raw: no pwd answer from the board')
        self.s.reset_input_buffer()
        self._write(cmd.encode() + b'\r')
        raw = self._read(wait, quiet, True)
        e = cmd.encode()
        i = raw.find(e)
        if i < 0:
            raise BoardError('run_raw: no echo of %r (got %r)' % (cmd, raw[-120:]))
        j = i + len(e)  # the echo line ends at its first \r or \n; skip it whole
        if raw[j:j + 1] == b'\r':
            j += 1
        if raw[j:j + 1] == b'\n':
            j += 1
        body = raw[j:]
        m = re.search(re.escape(cwd) + rb'> ?\Z', body)  # \Z: the prompt is the last byte
        if not m:
            raise BoardError('run_raw: no prompt %r at the end (got %r)' % (cwd, body[-120:]))
        body = body[:m.start()]              # drop the prompt; a glued output byte stays
        m = EXIT_B.search(body)             # and its [exit line, glued or own-line
        return body[:m.start()] if m else body

    def fetch(self, remote, local=None, size=None):
        """Read a remote file via hexdump; check contiguous offsets and the optional size."""
        data = b''
        for l in self.run('hexdump ' + remote, 300.0):
            m = HEX_RE.match(l)
            if m:
                if int(m.group(1), 16) != len(data):
                    raise BoardError('fetch %s: gap at offset %d (next line says %s)' % (remote, len(data), m.group(1)))
                data += bytes.fromhex(m.group(2).replace(' ', ''))
        if not data:
            raise BoardError('fetch %s: no data' % remote)
        if size is not None and len(data) != size:
            raise BoardError('fetch %s: got %d bytes, expected %d' % (remote, len(data), size))
        if local:
            with open(local, 'wb') as f:
                f.write(data)
        return data

    def expect_gcc(self, test_c, flags='', ccflags='', gccflags=''):
        """Compare the board's run of test_c (built by src/compiler/cc -S, as and ld) with a native
        gcc run; flags (e.g. -D NAME=1) go to both compilers, ccflags (e.g. -O) only to cc and
        gccflags only to gcc. Trailing white space is ignored."""
        name = os.path.splitext(os.path.basename(test_c))[0]
        bdir = os.path.join(ROOT, 'build', 'expect')
        os.makedirs(bdir, exist_ok=True)
        native = os.path.join(bdir, name + '.native')
        subprocess.run(['gcc', '-w'] + flags.split() + gccflags.split() + ['-o', native, test_c, '-lm'], check=True)
        want = [l.rstrip() for l in subprocess.run([native], capture_output=True, text=True).stdout.split('\n')]
        while want and not want[-1]:
            want.pop()
        binp = os.path.join(bdir, name + '.bin')
        asm = os.path.join(bdir, name + '.s')
        obj = os.path.join(bdir, name + '.o')
        subprocess.run([os.path.join(ROOT, 'src', 'compiler', 'cc'), '-S', '-mshort-data'] + flags.split() + ccflags.split() + ['-o', asm, test_c], check=True)
        subprocess.run([os.path.join(ROOT, 'build', 'host', 'as'), '-o', obj, asm], check=True)
        subprocess.run([os.path.join(ROOT, 'build', 'host', 'ld'), '-o', binp, obj], check=True)
        self.put(binp, '/src/%s.bin' % name)
        got = [l.rstrip() for l in self.run('/src/%s.bin' % name, 10.0)]
        if got == want:
            return True
        print('MISMATCH %s' % name)
        for l in difflib.unified_diff(want, got, 'gcc', 'board', lineterm=''):
            print(l)
        return False


def main(argv):
    if len(argv) == 3 and argv[1:3] == ['run', '--raw']:
        # argv validation before the port: bare 'run --raw' would otherwise fall
        # through to the plain run below and execute the literal '--raw' on the board
        print("board.py: run --raw needs a command: run --raw 'COMMAND' [WAIT_SECONDS]",
              file=sys.stderr)
        return 1
    try:
        if len(argv) >= 4 and argv[1] == 'put':
            Board().put(argv[2], argv[3])
        elif len(argv) >= 4 and argv[1] == 'run' and argv[2] == '--raw':
            sys.stdout.buffer.write(Board().run_raw(argv[3], float(argv[4]) if len(argv) > 4 else 15.0))
            sys.stdout.buffer.flush()
        elif len(argv) >= 3 and argv[1] == 'run':
            for l in Board().run(argv[2], float(argv[3]) if len(argv) > 3 else 3.0):
                print(l)
        elif len(argv) >= 4 and argv[1] == 'fetch':
            Board().fetch(argv[2], argv[3])
        elif len(argv) >= 3 and argv[1] == 'expect':
            ok = Board().expect_gcc(argv[2], ccflags=' '.join(argv[3:]), gccflags='-fsingle-precision-constant')
            print('ok: %s' % argv[2] if ok else 'FAIL: %s' % argv[2])
            return 0 if ok else 1
        else:
            print(__doc__)
            return 1
    except (BoardError, OSError, subprocess.CalledProcessError) as e:
        print('board.py: %s' % e, file=sys.stderr)
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv))
