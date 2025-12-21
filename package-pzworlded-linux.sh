#!/bin/bash
# Package PZWorldEd for Linux release
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="${SCRIPT_DIR}/build"
PACKAGE_DIR="${BUILD_DIR}/package"
WORLD_ED_DIR="${PACKAGE_DIR}/PZWorldEd"

echo "Packaging PZWorldEd for Linux..."

# Create directory structure (note: Qt looks for qt.conf in the app dir i.e. bin)
mkdir -p "${WORLD_ED_DIR}/bin"
mkdir -p "${WORLD_ED_DIR}/bin/plugins/tiled"   # if any tiled-specific plugins are built
mkdir -p "${WORLD_ED_DIR}/bin/bearer"
mkdir -p "${WORLD_ED_DIR}/bin/iconengines"
mkdir -p "${WORLD_ED_DIR}/bin/imageformats"
mkdir -p "${WORLD_ED_DIR}/bin/platforms"
mkdir -p "${WORLD_ED_DIR}/bin/styles"
mkdir -p "${WORLD_ED_DIR}/bin/translations"
mkdir -p "${WORLD_ED_DIR}/lib"
mkdir -p "${WORLD_ED_DIR}/config"
mkdir -p "${WORLD_ED_DIR}/docs"

# Copy main binary
echo "Copying binaries..."
if [ -f "${BUILD_DIR}/bin/PZWorldEd" ]; then
    cp "${BUILD_DIR}/bin/PZWorldEd" "${WORLD_ED_DIR}/bin/"
    chmod +x "${WORLD_ED_DIR}/bin/PZWorldEd"
    echo "  - PZWorldEd"
else
    echo "ERROR: PZWorldEd binary not found at ${BUILD_DIR}/bin/PZWorldEd"
    exit 1
fi

# Copy launcher script
echo "Copying launcher script..."
if [ -f "${SCRIPT_DIR}/PZWorldEd.sh" ]; then
    cp "${SCRIPT_DIR}/PZWorldEd.sh" "${WORLD_ED_DIR}/PZWorldEd.sh"
    chmod +x "${WORLD_ED_DIR}/PZWorldEd.sh"
    echo "  - PZWorldEd.sh"
else
    echo "ERROR: PZWorldEd.sh not found in project root"
    exit 1
fi

# Copy qt.conf into the application dir (bin) so Qt resolves plugin paths correctly
if [ -f "${SCRIPT_DIR}/qt.conf" ]; then
    cp "${SCRIPT_DIR}/qt.conf" "${WORLD_ED_DIR}/bin/qt.conf"
    echo "  - qt.conf (bin)"
else
    echo "  - WARNING: qt.conf not found; Qt plugins may not resolve"
fi

# Copy config files expected by the app
# Many components read from applicationDirPath()/../config or directly from applicationDirPath()
echo "Copying config files..."
# Files expected in bin (applicationDirPath) at runtime
for bin_cfg in Roads.txt Rules.txt Blends.txt MapBaseXML.txt; do
    if [ -f "${SCRIPT_DIR}/${bin_cfg}" ]; then
        cp "${SCRIPT_DIR}/${bin_cfg}" "${WORLD_ED_DIR}/bin/"
        echo "  - ${bin_cfg} (bin)"
    else
        echo "  - WARNING: ${bin_cfg} not found in project root"
    fi
done

# Files expected in ../config relative to bin (Preferences::appConfigPath on UNIX)
for cfg in WorldDefaults.txt MapToPNG.txt; do
    if [ -f "${SCRIPT_DIR}/${cfg}" ]; then
        cp "${SCRIPT_DIR}/${cfg}" "${WORLD_ED_DIR}/config/"
        echo "  - ${cfg} (config)"
    fi
done

# Copy shared libraries built with the project
echo "Copying shared libraries..."
if [ -d "${BUILD_DIR}/lib" ]; then
    if compgen -G "${BUILD_DIR}/lib/*.so*" > /dev/null; then
        cp -a "${BUILD_DIR}/lib"/*.so* "${WORLD_ED_DIR}/lib/" 2>/dev/null || true
        echo "  - Copied from build/lib"
    fi
fi

# Try to copy Qt plugins from common system locations into bin/plugins
echo "Copying Qt plugins..."
QT_PLUGIN_PATHS=(
    "/usr/lib/x86_64-linux-gnu/qt5/plugins"
    "/usr/lib/qt5/plugins"
    "/usr/local/lib/qt5/plugins"
    "${BUILD_DIR}/share/qt5/plugins"
)

# Try qtpaths for more accurate plugin location if available
if command -v qtpaths >/dev/null 2>&1; then
    QT_PLUGIN_PATHS=("$(qtpaths --plugin-dir)" "${QT_PLUGIN_PATHS[@]}")
elif command -v qtpaths-qt5 >/dev/null 2>&1; then
    QT_PLUGIN_PATHS=("$(qtpaths-qt5 --plugin-dir)" "${QT_PLUGIN_PATHS[@]}")
fi

for QT_PLUGINS in "${QT_PLUGIN_PATHS[@]}"; do
    if [ -d "${QT_PLUGINS}" ]; then
        echo "  - Found Qt plugins at ${QT_PLUGINS}"
        # platforms
        if [ -d "${QT_PLUGINS}/platforms" ]; then
            cp -a "${QT_PLUGINS}/platforms"/*.so "${WORLD_ED_DIR}/bin/platforms/" 2>/dev/null || true
        fi
        # imageformats
        if [ -d "${QT_PLUGINS}/imageformats" ]; then
            cp -a "${QT_PLUGINS}/imageformats"/*.so "${WORLD_ED_DIR}/bin/imageformats/" 2>/dev/null || true
        fi
        # iconengines
        if [ -d "${QT_PLUGINS}/iconengines" ]; then
            cp -a "${QT_PLUGINS}/iconengines"/*.so "${WORLD_ED_DIR}/bin/iconengines/" 2>/dev/null || true
        fi
        # bearer
        if [ -d "${QT_PLUGINS}/bearer" ]; then
            cp -a "${QT_PLUGINS}/bearer"/*.so "${WORLD_ED_DIR}/bin/bearer/" 2>/dev/null || true
        fi
        # styles
        if [ -d "${QT_PLUGINS}/styles" ]; then
            cp -a "${QT_PLUGINS}/styles"/*.so "${WORLD_ED_DIR}/bin/styles/" 2>/dev/null || true
        fi
        break
    fi
done

# Translations, if available
echo "Copying translations..."
if [ -d "${BUILD_DIR}/translations" ]; then
    cp -a "${BUILD_DIR}/translations"/*.qm "${WORLD_ED_DIR}/bin/translations/" 2>/dev/null || true
    echo "  - Translation files"
fi

# Docs (optional)
if [ -d "${SCRIPT_DIR}/docs" ]; then
    cp -a "${SCRIPT_DIR}/docs"/* "${WORLD_ED_DIR}/docs/" 2>/dev/null || true
    echo "  - Documentation files"
fi

# Copy desktop entry and MIME definition for .pzw
echo "Copying desktop entry and MIME definition..."
if [ -f "${SCRIPT_DIR}/worlded.desktop" ]; then
    cp "${SCRIPT_DIR}/worlded.desktop" "${WORLD_ED_DIR}/worlded.desktop"
    echo "  - worlded.desktop"
else
    echo "  - WARNING: worlded.desktop not found (skipping)"
fi
if [ -f "${SCRIPT_DIR}/share/mime/packages/worlded-pzw.xml" ]; then
    mkdir -p "${WORLD_ED_DIR}/mime/packages"
    cp "${SCRIPT_DIR}/share/mime/packages/worlded-pzw.xml" "${WORLD_ED_DIR}/mime/packages/"
    echo "  - mime/packages/worlded-pzw.xml"
else
    echo "  - WARNING: share/mime/packages/worlded-pzw.xml not found (skipping)"
fi

# Copy simple user installer script
echo "Copying installer script..."
if [ -f "${SCRIPT_DIR}/install-worlded-linux.sh" ]; then
    cp "${SCRIPT_DIR}/install-worlded-linux.sh" "${WORLD_ED_DIR}/install.sh"
    chmod +x "${WORLD_ED_DIR}/install.sh"
    echo "  - install.sh"
else
    echo "  - WARNING: install-worlded-linux.sh not found (skipping)"
fi

# Copy application icon
echo "Copying application icon..."
ICON_SRC_32="${SCRIPT_DIR}/src/editor/images/worlded-icon-32.png"
if [ -f "${ICON_SRC_32}" ]; then
    mkdir -p "${WORLD_ED_DIR}/icons"
    cp "${ICON_SRC_32}" "${WORLD_ED_DIR}/icons/worlded.png"
    echo "  - icons/worlded.png"
else
    echo "  - WARNING: ${ICON_SRC_32} not found (skipping)"
fi

# Clean backup files
echo "Cleaning up backup files..."
find "${WORLD_ED_DIR}" -name "*.bak" -delete || true

# Copy README into package root
echo "Copying README..."
if [ -f "${SCRIPT_DIR}/README.md" ]; then
    cp "${SCRIPT_DIR}/README.md" "${PACKAGE_DIR}/PZWorldEd/README.md"
    echo "  - README.md (at package root)"
else
    echo "  - WARNING: README.md not found"
fi

# Done
echo ""
echo "✓ Packaging complete!"
echo ""
echo "Package location: ${WORLD_ED_DIR}"
echo ""
echo "Structure:"
echo "  PZWorldEd/"
echo "  ├── bin/"
echo "  │   ├── PZWorldEd"
echo "  │   ├── qt.conf"
echo "  │   ├── Roads.txt Rules.txt Blends.txt MapBaseXML.txt"
echo "  │   ├── plugins/ (Qt plugins: platforms, imageformats, ...)"
echo "  │   └── translations/"
echo "  ├── lib/"
echo "  │   └── *.so*"
echo "  ├── config/"
echo "  │   └── WorldDefaults.txt MapToPNG.txt"
echo "  ├── docs/"
echo "  ├── mime/"
echo "  │   └── packages/worlded-pzw.xml"
echo "  ├── icons/"
echo "  │   └── worlded.png"
echo "  ├── worlded.desktop"
echo "  ├── install.sh"
echo "  └── PZWorldEd.sh (launcher)"
echo ""
echo "To test:"
echo "  cd ${WORLD_ED_DIR}"
echo "  ./PZWorldEd.sh"
echo ""
echo "To create a combined release with TileZed:"
echo "  cd ${PACKAGE_DIR}"
echo "  tar -czf TileZed-PZWorldEd-linux.tar.gz TileZed/ PZWorldEd/"
echo ""
