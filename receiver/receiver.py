#!/usr/bin/env python3
"""接收 ScreenCast 帧：存 latest.jpg，并以 http://127.0.0.1:9001/ 提供最新帧。"""
import argparse, socket, struct, threading
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path

HEADER = struct.Struct(">4sBHHQI")  # magic, ver, w, h, ts_ms, len
latest = {"jpeg": b"", "meta": None}
lock = threading.Lock()

def read_exact(conn, n):
    buf = b""
    while len(buf) < n:
        chunk = conn.recv(n - len(buf))
        if not chunk: raise ConnectionError("closed")
        buf += chunk
    return buf

def handle(conn, out: Path):
    with conn:
        try:
            while True:
                magic, ver, w, h, ts, length = HEADER.unpack(read_exact(conn, HEADER.size))
                if magic != b"MSCF" or ver != 1 or not (0 < length <= 20_000_000):
                    raise ValueError(f"bad header {magic} v{ver} len={length}")
                jpeg = read_exact(conn, length)
                if not (jpeg[:2] == b"\xff\xd8" and jpeg[-2:] == b"\xff\xd9"):
                    raise ValueError("not jpeg")
                with lock:
                    latest.update(jpeg=jpeg, meta=(w, h, ts))
                out.write_bytes(jpeg)
                print(f"frame {w}x{h} {length}B ts={ts}", flush=True)
        except (ConnectionError, ValueError) as e:
            print("client done:", e, flush=True)

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        with lock: jpeg = latest["jpeg"]
        if not jpeg:
            self.send_response(503); self.end_headers(); self.wfile.write(b"no frame yet"); return
        self.send_response(200)
        self.send_header("Content-Type", "image/jpeg")
        self.send_header("Content-Length", str(len(jpeg)))
        self.end_headers(); self.wfile.write(jpeg)
    def log_message(self, *a): pass

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--host", default="0.0.0.0"); ap.add_argument("--port", type=int, default=9000)
    ap.add_argument("--http-port", type=int, default=9001)
    ap.add_argument("--out", default="latest.jpg")
    a = ap.parse_args()
    threading.Thread(target=HTTPServer(("127.0.0.1", a.http_port), Handler).serve_forever, daemon=True).start()
    print(f"listen {a.host}:{a.port}, http://127.0.0.1:{a.http_port}/")
    with socket.create_server((a.host, a.port), reuse_port=True) as srv:
        while True:
            conn, addr = srv.accept(); print("from", addr)
            threading.Thread(target=lambda: handle(conn, Path(a.out)), daemon=True).start()

if __name__ == "__main__":
    main()
