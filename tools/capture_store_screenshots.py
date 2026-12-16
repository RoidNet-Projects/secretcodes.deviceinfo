#!/usr/bin/env python3
"""Capture real in-app store screenshots on an Android emulator via adb."""
import os, re, subprocess, time

PKG = "com.roidnet.secretcodes.deviceinfo"
APK = "build/app/outputs/flutter-apk/app-release.apk"
W, H = 1080, 1920

def adb(*args, check=False):
    r = subprocess.run(["adb", *args], capture_output=True, text=True, timeout=90)
    if check and r.returncode != 0:
        print("adb failed", args, r.stdout, r.stderr)
    return r

def dump():
    adb("shell", "uiautomator", "dump", "/sdcard/w.xml")
    return adb("exec-out", "cat", "/sdcard/w.xml").stdout

def tap(x, y):
    adb("shell", "input", "tap", str(int(x)), str(int(y)))
    time.sleep(2.5)

def tap_text(label, min_y=0, max_y=H):
    xml = dump()
    hits = []
    for m in re.finditer(r'(?:text|content-desc)="([^"]*)"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', xml):
        if m.group(1) == label:
            x1, y1, x2, y2 = map(int, m.groups()[1:])
            cy = (y1 + y2) // 2
            if min_y <= cy <= max_y:
                hits.append(((x1 + x2) // 2, cy))
    if not hits:
        print("TEXT NOT FOUND:", label)
        return False
    x, y = max(hits, key=lambda p: p[1])
    print("tap", label, x, y)
    tap(x, y)
    return True

def shot(lang, n):
    path = f"store/google-play/{lang}/images/phoneScreenshots/{n:02d}.png"
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        subprocess.run(["adb", "exec-out", "screencap", "-p"], stdout=f, check=True)
    print("SHOT", path, os.path.getsize(path))

def swipe_up():
    adb("shell", "input", "swipe", "540", "1400", "540", "550", "400")
    time.sleep(2)

def back():
    adb("shell", "input", "keyevent", "4")
    time.sleep(2)

def launch():
    adb("shell", "am", "force-stop", PKG)
    adb("shell", "am", "start", "-n", f"{PKG}/.MainActivity")
    time.sleep(11)

def sequence(lang, labels):
    # 1 home, 2 home scrolled, 3 codes, 4 codes scrolled,
    # 5 diagnostics, 6 diagnostics scrolled, 7 settings, 8 dialer
    shot(lang, 1)
    swipe_up(); shot(lang, 2)
    tap_text(labels["codes"], min_y=1500); shot(lang, 3)
    swipe_up(); shot(lang, 4)
    back()
    tap_text(labels["diagnostics"], min_y=1500); shot(lang, 5)
    swipe_up(); shot(lang, 6)
    back()
    tap_text(labels["settings"], min_y=1500); shot(lang, 7)
    back()
    if not tap_text(labels["dialer"]):
        tap(W * 0.82, H * 0.045)
    shot(lang, 8)
    back()

def main():
    adb("wait-for-device")
    adb("shell", "wm", "size", "1080x1920")
    print(adb("install", "-r", APK).stdout)
    adb("shell", "pm", "clear", PKG)
    launch()
    # UMP consent if shown, then disclaimer agree
    tap_text("Consent")
    tap_text("I Understand & Agree")
    time.sleep(2)
    sequence("en-US", {"codes": "Secret Codes", "diagnostics": "Diagnostics Hub",
                       "settings": "Settings", "dialer": "Dialer Simulator"})
    # Arabic via per-app locale (Android 13+)
    print(adb("shell", "cmd", "locale", "set-app-locales", PKG, "--locales", "ar").stdout)
    launch()
    tap_text("قرأت وموافق على المتابعة")
    sequence("ar", {"codes": "دليل الأكواد", "diagnostics": "مركز التشخيص",
                    "settings": "الإعدادات", "dialer": "محاكي الاتصال"})
    print("CAPTURE DONE")

if __name__ == "__main__":
    main()
