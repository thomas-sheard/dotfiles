#!/bin/sh

THEME="$HOME/.config/theme/apply"
current=$("$THEME" current)

# not strictly a toggle as much as a reset to default themes;
# doesn't even need to be a dark and light toggle, just choose two themes to swap between

LIGHT="light-nord"
DARK="nord"

echo "Current theme is $current"
if [ "$current" != $DARK ]; then
  "$THEME" "$DARK"
else
  "$THEME" "$LIGHT"
fi
