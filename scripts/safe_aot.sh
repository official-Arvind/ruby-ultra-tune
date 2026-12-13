#!/system/bin/sh
# Safe AOT optimizer: compiles only uncompiled 3rd-party apps stuck on verify/quicken,
# strictly skipping system apps, Xposed/LSPosed modules, root managers, and hooked/patched apps.
SKIP_RE="xposed|lsposed|apatch|magisk|kernelsu|zygisk|instaeclipse|cameratools|hidemyapp|tricky|shamiko|wppenhacer|wmods|snapenhance|morphe|revanced|speed\.hook|camera4k60|amznkiller|adsremover|whatsapp|instagram|telegram|facebook|youtube|apps\.photos|reddit|amazon\.appmanager|miui\."
compiled=0
for pkg in $(pm list packages -3 2>/dev/null | cut -d: -f2); do
    echo "$pkg" | grep -qiE "$SKIP_RE" && continue
    st=$(dumpsys package "$pkg" 2>/dev/null | grep -m1 "status=" | sed "s/.*status=\([a-zA-Z0-9_-]*\).*/\1/")
    case "$st" in
        verify|quicken|extract)
            cmd package compile -m speed -f "$pkg" >/dev/null 2>&1 && compiled=$((compiled + 1))
            ;;
    esac
done
echo "Safe AOT done: $compiled apps optimized"
