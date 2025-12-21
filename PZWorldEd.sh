#!/bin/sh

# Get the app name from the script filename
appname=$(basename "$0" | sed 's/\.sh$//')

# Get the directory of the script, fully resolved
dirname=$(dirname "$(realpath "$0")")

# Set library path
LD_LIBRARY_PATH="$dirname/lib"
export LD_LIBRARY_PATH

# Set temp directory to avoid tmpfs issues
TMPDIR="$dirname/tmp"
mkdir -p "$TMPDIR"
export TMPDIR

# ---- Qt / KDE fix ----
export QT_STYLE_OVERRIDE=fusion
export QT_QPA_PLATFORMTHEME=generic
export QT_QPA_PLATFORM=xcb
# ----------------------

# Run the actual application
"$dirname/bin/$appname" "$@"

# ldd "$dirname/bin/$appname"
