"""Preserve the themed resource alias before zipalign and signing a 4.4.1 APK."""
import sys
from zipfile import ZipFile, ZIP_DEFLATED

icon = "res/mipmap-anydpi-v26/icon.xml"
themed = "res/mipmap-anydpi-v26/themed_icon.xml"
with ZipFile(sys.argv[1], "a") as apk:
    if any(n.startswith("META-INF/") and n.endswith((".RSA", ".DSA", ".EC")) for n in apk.namelist()):
        sys.exit("Run this on the unsigned export only.")
    # Godot moved the themed XML to icon.xml. resources.arsc still lists both.
    if themed not in apk.namelist():
        apk.writestr(themed, apk.read(icon), compress_type=ZIP_DEFLATED)
