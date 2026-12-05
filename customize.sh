#!/system/bin/sh
# Ruby Ultra Tune v3.0.1 Installer
SKIPUNZIP=0

ui_print ""
ui_print "============================================"
ui_print "   Ruby Ultra Tune v3.0.1              "
ui_print "   by Arvind Ji — Redmi Note 12 Pro 5G      "
ui_print "============================================"
ui_print "  * Zero-Daemon Demand-Driven 120Hz Engine"
ui_print "  * Immutable Flashlight & Hotspot Lock"
ui_print "  * F2FS / installd Deadlock Prevention"
ui_print "  * Cool Idle Battery & Safe Thermals"
ui_print "============================================"
ui_print ""

set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm_recursive "$MODPATH/scripts" 0 0 0755 0755
set_perm_recursive "$MODPATH/webroot" 0 0 0755 0644

ui_print "  [OK] Installation complete! Reboot to apply."
ui_print ""
