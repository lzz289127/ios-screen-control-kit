#!/usr/bin/env python3
"""校验现成 WDA.ipa 结构（不重新分发二进制）。用法: check_wda.py <WDA.ipa>"""
import plistlib, sys, zipfile
z = zipfile.ZipFile(sys.argv[1])
names = z.namelist()
app = [n for n in names if n.endswith("-Runner.app/Info.plist")]
assert app, "no Runner.app"
assert any(".xctest/" in n for n in names), "no xctest bundle"
p = plistlib.loads(z.read(app[0]))
print("bundle:", p.get("CFBundleIdentifier"), "version:", p.get("CFBundleShortVersionString"))
print("OK: WDA ipa structure valid, self-sign then launch via pymobiledevice3/Appium")
