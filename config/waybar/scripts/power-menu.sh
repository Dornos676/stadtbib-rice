#!/usr/bin/env bash
# Power menu using walker in dmenu mode

OPTIONS="⏻  Shutdown\n  Reboot\n  Logout\n  Suspend\n  Cancel"

CHOICE=$(printf "$OPTIONS" | walker --dmenu --prompt "Power  ")

case "$CHOICE" in
    "⏻  Shutdown") systemctl poweroff ;;
    "  Reboot")   systemctl reboot ;;
    "  Logout")   hyprctl dispatch exit ;;
    "  Suspend")  systemctl suspend ;;
    *)             exit 0 ;;
esac
