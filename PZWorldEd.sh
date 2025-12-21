#!/bin/sh
appname=`basename $0 | sed s,\.sh$,,`

dirname=`dirname $0`
tmp="${dirname#?}"

if [ "${dirname%$tmp}" != "/" ]; then
dirname=$PWD/$dirname
fi
LD_LIBRARY_PATH=$dirname/lib
export LD_LIBRARY_PATH

# Set temp directory to avoid tmpfs issues
TMPDIR=$dirname/tmp
mkdir -p "$TMPDIR"
export TMPDIR

# ---- Qt / KDE fix ----
export QT_STYLE_OVERRIDE=fusion
export QT_QPA_PLATFORMTHEME=generic
export QT_QPA_PLATFORM=xcb
# ----------------------

"$dirname/bin/$appname" "$@"

# ldd $dirname/bin/$appname
