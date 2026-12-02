#!/usr/bin/env python3
"""Shared telnet session helpers for the check_* tools, extracted from check_telnetd.py.

The telnet `Client` and the `Reader` that watches a stream, the login, and `send_naws`.
`fail` is an explicit callable (a function taking one message): check_telnetd passes its
own recorder; callers that want hard stops pass a raising one.
"""
import re, socket, threading, time

IAC, DONT, DO, WONT, WILL, SB, SE, IP = 255, 254, 253, 252, 251, 250, 240, 244
HELLO = bytes([IAC, WILL, 1, IAC, WILL, 3, IAC, DO, 31])
PW = 'sesame'


def send_naws(w, h):
    """The IAC SB NAWS w h IAC SE bytes announcing a w x h window."""
    return bytes([IAC, SB, 31, w >> 8, w & 255, h >> 8, h & 255, IAC, SE])


class Reader:
    """Collects what a stream sends, so a check can wait for a pattern."""
    def __init__(self, read, fail):
        self.fail = fail
        self.buf = b''; self.seen = b''; self.eof = False; self.lock = threading.Lock()
        threading.Thread(target=self._run, args=(read,), daemon=True).start()

    def _run(self, read):
        while True:
            try: d = read()
            except (OSError, ValueError): d = b''
            if not d: self.eof = True; return
            with self.lock: self.buf += d

    def wait(self, what, timeout=10.0, name=''):
        """Waits until the bytes or the regex turn up after the mark; True and moves the mark past them."""
        t0 = time.time()
        while time.time() - t0 < timeout:
            with self.lock:
                m = what.search(self.buf) if isinstance(what, re.Pattern) else None
                i = -1 if isinstance(what, re.Pattern) else self.buf.find(what)
                if m or i >= 0:
                    end = m.end() if m else i + len(what)
                    self.seen = self.buf[:end]; self.buf = self.buf[end:]
                    return True
            if self.eof: break
            time.sleep(0.02)
        self.fail('%s: no %r in %r' % (name, what, self.buf[-300:]))
        return False

    def closed(self, timeout=5.0, name=''):
        t0 = time.time()
        while time.time() - t0 < timeout:
            if self.eof: return True
            time.sleep(0.02)
        self.fail('%s: still open' % name)
        return False


class Client:
    def __init__(self, host, port, fail):
        self.s = socket.create_connection((host, port), 10)
        self.s.settimeout(None)
        self.r = Reader(lambda: self.s.recv(4096), fail)

    def send(self, b):
        self.s.sendall(b.encode() if isinstance(b, str) else b)

    def login(self, name):
        self.r.wait(b'password: ', name=name + ' prompt')
        self.send(PW + '\r\n')
        return self.r.wait(b'Press Enter for a prompt.\r\n', name=name + ' login')

    def close(self):                    # shutdown first: the reader thread's recv keeps a bare close from sending FIN
        try: self.s.shutdown(socket.SHUT_RDWR)
        except OSError: pass
        try: self.s.close()
        except OSError: pass
