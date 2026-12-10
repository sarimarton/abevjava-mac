#!/bin/bash
# Builds ÁNYK.app, a launcher that runs NAV's ÁNYK (abevjava) natively on Apple Silicon with Oracle Java 8.
# Usage: ./make-anyk-app.sh [destination folder, default /Applications]
set -euo pipefail

DEST="${1:-/Applications}"
APP="$DEST/ÁNYK.app"

# NAV's installer records the install dir here as "abevjava.path = <dir>".
ABEV_DIR="$(sed -n 's/^abevjava\.path *= *//p' "$HOME/.abevjava/abevjavapath.cfg" 2>/dev/null | head -n 1)"
if [ ! -f "$ABEV_DIR/abevjava.jar" ]; then
    echo "Nem találom az ÁNYK telepítését (~/.abevjava/abevjavapath.cfg). Előbb telepítsd az ÁNYK-t." >&2
    exit 1
fi
if [ -e "$APP" ]; then
    echo "Már létezik: $APP (töröld, ha újra akarod építeni)." >&2
    exit 1
fi

mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

cat > "$APP/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleDevelopmentRegion</key>
	<string>hu</string>
	<key>CFBundleDisplayName</key>
	<string>ÁNYK</string>
	<key>CFBundleExecutable</key>
	<string>anyk</string>
	<key>CFBundleIconFile</key>
	<string>abevjava</string>
	<key>CFBundleIdentifier</key>
	<string>local.anyk-launcher</string>
	<key>CFBundleInfoDictionaryVersion</key>
	<string>6.0</string>
	<key>CFBundleName</key>
	<string>ÁNYK</string>
	<key>CFBundlePackageType</key>
	<string>APPL</string>
	<key>CFBundleShortVersionString</key>
	<string>1.0</string>
	<key>CFBundleVersion</key>
	<string>1</string>
	<key>LSMinimumSystemVersion</key>
	<string>11.0</string>
	<key>NSHighResolutionCapable</key>
	<true/>
</dict>
</plist>
EOF

cat > "$APP/Contents/MacOS/anyk" <<'EOF'
#!/bin/bash
# Starts NAV's ÁNYK (abevjava) on the native arm64 Oracle Java 8.
# NAV supports ÁNYK only on Java 8; this one (java.com) also bundles JavaFX, used by the "KAÜ portál" login mode.

exec >"$HOME/Library/Logs/ANYK-launcher.log" 2>&1

fail() {
    osascript -e "display alert \"ÁNYK\" message \"$1\" as critical" >/dev/null
    exit 1
}

ICON="$(cd "$(dirname "$0")/../Resources" && pwd)/abevjava.icns"

# NAV's installer records the install dir here as "abevjava.path = <dir>".
ABEV_DIR="$(sed -n 's/^abevjava\.path *= *//p' "$HOME/.abevjava/abevjavapath.cfg" 2>/dev/null | head -n 1)"
[ -f "$ABEV_DIR/abevjava.jar" ] || fail "Nem találom az ÁNYK telepítését (~/.abevjava/abevjavapath.cfg)."

JAVA="/Library/Internet Plug-Ins/JavaAppletPlugin.plugin/Contents/Home/bin/java"
[ -x "$JAVA" ] || JAVA="$(/usr/libexec/java_home -v 1.8 2>/dev/null)/bin/java"
[ -x "$JAVA" ] || fail "Nincs telepítve Java 8 (java.com/download)."

cd "$ABEV_DIR" || fail "Nem érhető el: $ABEV_DIR"
. ./setenv

# Same two steps as NAV's abevjava_start: boot.jar applies a pending framework
# update from upgrade/, then the program itself replaces this script's process.
"$JAVA" $MEMORY_OPTS -jar boot.jar
exec "$JAVA" $MEMORY_OPTS $TUNING_OPTS $RUN_OPTS $XML_OPTS \
    -Xdock:name=ÁNYK -Xdock:icon="$ICON" \
    -jar abevjava.jar cfg=cfg.enyk
EOF
chmod +x "$APP/Contents/MacOS/anyk"

# NAV's installer leaves its icon in an otherwise empty abevjava.app skeleton.
NAV_ICON="$ABEV_DIR/abevjava.app/Contents/Resources/abevjava.icns"
if [ -f "$NAV_ICON" ]; then
    cp "$NAV_ICON" "$APP/Contents/Resources/abevjava.icns"
fi
xattr -dr com.apple.quarantine "$APP" 2>/dev/null || true

case "$DEST" in
    /Applications|"$HOME/Applications")
        /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$APP"
        ;;
esac

echo "Kész: $APP"
