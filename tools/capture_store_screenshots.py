#!/usr/bin/env python3
"""Capture real in-app store screenshots on an Android emulator via adb (coordinate taps, 1080x1920)."""
import os, subprocess, time
PKG = "com.roidnet.secretcodes.deviceinfo"
APK = "build/app/outputs/flutter-apk/app-release.apk"
def adb(*args):
    return subprocess.run(["adb", *args], capture_output=True, text=True, timeout=90)
def tap(x, y, wait=3):
    adb("shell", "input", "tap", str(int(x)), str(int(y))); time.sleep(wait)
def shot(lang, n):
    path = f"store/google-play/{lang}/images/phoneScreenshots/{n:02d}.png"
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        subprocess.run(["adb", "exec-out", "screencap", "-p"], stdout=f, check=True, timeout=60)
    print("SHOT", path, os.path.getsize(path), flush=True)
def swipe_up():
    adb("shell", "input", "swipe", "540", "1400", "540", "550", "400"); time.sleep(2)
def back():
    adb("shell", "input", "keyevent", "4"); time.sleep(2)
def launch():
    adb("shell", "am", "force-stop", PKG)
    adb("shell", "am", "start", "-n", f"{PKG}/.MainActivity"); time.sleep(11)
def sequence(lang, rtl):
    # bottom nav centers (1080 wide, 4 items); RTL mirrors order
    codes_x = 675 if rtl else 405
    diag_x = 405 if rtl else 675
    settings_x = 135 if rtl else 945
    dialer_x = 189 if rtl else 891
    shot(lang, 1)
    swipe_up(); shot(lang, 2)
    tap(codes_x, 1785); shot(lang, 3)
    swipe_up(); shot(lang, 4)
    back()
    tap(diag_x, 1785); shot(lang, 5)
    swipe_up(); shot(lang, 6)
    back()
    tap(settings_x, 1785); shot(lang, 7)
    back()
    tap(dialer_x, 135); shot(lang, 8)
    back()
def main():
    adb("wait-for-device")
    adb("shell", "wm", "size", "1080x1920")
    adb("shell", "cmd", "connectivity", "airplane-mode", "enable")
    print(adb("install", "-r", APK).stdout)
    adb("shell", "pm", "clear", PKG)
    launch()
    tap(664, 1285)  # I Understand & Agree
    sequence("en-US", rtl=False)
    print(adb("shell", "cmd", "locale", "set-app-locales", PKG, "--locales", "ar").stdout)
    launch()
    sequence("ar", rtl=True)
    print("CAPTURE DONE")
if __name__ == "__main__":
    main()
