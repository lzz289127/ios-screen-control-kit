import socket, struct, subprocess, sys, time, urllib.request
from pathlib import Path
HERE = Path(__file__).parent
def frame(jpeg=b"\xff\xd8hello\xff\xd9", w=960, h=2079, ts=42):
    return struct.pack(">4sBHHQI", b"MSCF", 1, w, h, ts, len(jpeg)) + jpeg
def test_receiver_roundtrip(tmp_path):
    out = tmp_path / "latest.jpg"
    p = subprocess.Popen([sys.executable, str(HERE/"receiver.py"), "--port", "19000", "--http-port", "19001", "--out", str(out)])
    try:
        for _ in range(50):
            try:
                with socket.create_connection(("127.0.0.1", 19000), timeout=1) as s:
                    s.sendall(frame()); s.sendall(frame(b"\xff\xd8second\xff\xd9", ts=43)); break
            except OSError: time.sleep(0.1)
        for _ in range(50):
            if out.exists() and b"second" in out.read_bytes(): break
            time.sleep(0.1)
        assert b"second" in out.read_bytes()
        assert b"second" in urllib.request.urlopen("http://127.0.0.1:19001/", timeout=2).read()
    finally:
        p.terminate(); p.wait(timeout=5)
