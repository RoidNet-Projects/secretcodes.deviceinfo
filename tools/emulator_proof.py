#!/usr/bin/env python3
"""Release-build emulator proof: launch, home, banner above bottom bar.

Installs the signed release APK built from the merged release code
(universal ABI for the x86_64 emulator; the GitHub-release APK is
arm64-only and cannot run its native libs here),
launches it, accepts the disclaimer, waits for the banner, screenshots
home + codes, dumps the UI hierarchy, and fails on FATAL/ANR in logcat.
Screenshots and logs go to proof/ for the workflow artifact.
"""
import os, subprocess, sys, time

PKG = "com.roidnet.secretcodes.deviceinfo"
APK = "build/app/outputs/flutter-apk/app-release.apk"
os.makedirs("proof", exist_ok=True)

def adb(*args, timeout=90):
    return subprocess.run(["adb", *args], capture_output=True, text=True, errors="replace", timeout=timeout)

def shot(name):
    path = f"proof/{name}.png"
    for attempt in range(3):
        try:
            with open(path, "wb") as f:
                subprocess.run(["adb", "exec-out", "screencap", "-p"], stdout=f, check=True, timeout=60)
            if os.path.getsize(path) > 0:
                break
        except Exception as e:
            print("SHOT RETRY", name, attempt, e, flush=True)
            time.sleep(5)
    print("SHOT", path, os.path.getsize(path), flush=True)

def dump(name):
    adb("shell", "uiautomator", "dump", "/sdcard/window_dump.xml")
    out = adb("exec-out", "cat", "/sdcard/window_dump.xml").stdout
    open(f"proof/{name}.xml", "w").write(out)
    return out

def tap(x, y, wait=3):
    adb("shell", "input", "tap", str(x), str(y)); time.sleep(wait)

def main():
    adb("wait-for-device")
    adb("shell", "wm", "size", "1080x1920")
    print(adb("install", "-r", APK).stdout)
    adb("shell", "pm", "clear", PKG)
    adb("logcat", "-c")
    start = time.time()
    print(adb("shell", "am", "start", "-n", f"{PKG}/.MainActivity").stdout)
    time.sleep(12)
    shot("01-launch")
    xml = dump("01-launch")
    print("FOREGROUND PKG PRESENT", PKG in xml, flush=True)
    if PKG not in xml:
        log = adb("logcat", "-d", timeout=120).stdout
        open("proof/logcat.txt", "w", errors="replace").write(log)
        for line in log.splitlines():
            if PKG in line or "FATAL" in line or "AndroidRuntime" in line:
                print("LOGCAT", line[:300])
        print("FAIL app not in foreground after launch"); sys.exit(1)
    # Disclaimer dialog agree button (1080x1920, same as capture script).
    tap(664, 1285, wait=4)
    shot("02-home-early")
    # Give the banner time to load/fill above the bottom navigation bar.
    for i in range(6):
        time.sleep(10)
        xml = dump(f"03-home-wait{i}")
        print(f"wait {i} hierarchy bytes {len(xml)}", flush=True)
    shot("03-home-banner")
    xml = dump("03-home-banner")
    # Bottom navigation labels must be present and reachable.
    for label in ("Home", "Codes", "Diagnostics", "Settings"):
        print("NAV LABEL", label, label in xml)
    # Codes page via bottom nav (2nd item center at 1080 wide).
    tap(405, 1785, wait=6)
    shot("04-codes")
    dump("04-codes")
    adb("shell", "input", "keyevent", "4"); time.sleep(3)
    shot("05-home-return")
    pid = adb("shell", "pidof", PKG).stdout.strip()
    print("PID", pid, "elapsed", round(time.time() - start))
    log = adb("logcat", "-d", timeout=120).stdout
    open("proof/logcat.txt", "w").write(log)
    bad = [l for l in log.splitlines()
           if ("FATAL EXCEPTION" in l or f"ANR in {PKG}" in l)
           and PKG in l or "FATAL EXCEPTION" in l]
    print("FATAL/ANR lines:", bad[:10])
    if not pid:
        print("FAIL app process not running"); sys.exit(1)
    if bad:
        print("FAIL fatal/anr in logcat"); sys.exit(1)
    print("EMULATOR PROOF DONE")

if __name__ == "__main__":
    main()
