#!/system/bin/sh
# Ruby Ultra Tune v3.3.3 Installer
SKIPUNZIP=0

ui_print ""
ui_print "============================================"
ui_print "   Ruby Ultra Tune v3.3.3 (vCode 44)        "
ui_print "   by Arvind Ji — Redmi Note 12 Pro 5G      "
ui_print "============================================"
ui_print "  * Universal Zero-Floor 120Hz Engine"
ui_print "  * Persistent 5m Deep Doze & Cached Cap (32)"
ui_print "  * Immutable Flashlight & Hotspot Lock"
ui_print "  * 6GB Zero-Allocstall VM & F2FS Tuning"
ui_print "============================================"
ui_print ""

set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm_recursive "$MODPATH/scripts" 0 0 0755 0755
set_perm_recursive "$MODPATH/webroot" 0 0 0755 0644

ui_print "  [OK] Installation complete! Reboot to apply."
ui_print ""
