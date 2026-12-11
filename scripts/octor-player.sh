#!/usr/bin/env bash
# Octor Player on this machine.
#   octor-player            start the installed build
#   octor-player dev        build from source and run right now (no install); use this to test changes
#   octor-player install    build from source, install to ~/.local, add the menu entry
set -euo pipefail

REPO="${OCTOR_PLAYER_REPO:-$HOME/Projects/octo-player-fork}"
JAVA_HOME="${OCTOR_JDK:-$HOME/.local/jdks/jdk-25.0.5.1+2}"
APP="$HOME/.local/share/octor-player"
export JAVA_HOME PATH="$JAVA_HOME/bin:$PATH"

gradle() { (cd "$REPO" && ./gradlew -Dorg.gradle.java.installations.paths="$JAVA_HOME" "$@"); }

case "${1:-run}" in
  run)
    exec "$APP/bin/Octo" ;;
  dev)
    gradle :desktop:run ;;
  install)
    gradle :desktop:createDistributable -PoctoBuild="$(git -C "$REPO" rev-list --count HEAD)"
    src="$(find "$REPO/desktop/build/compose/binaries/main/app" -maxdepth 1 -mindepth 1 -type d | head -1)"
    rm -rf "$APP" && mkdir -p "$APP" "$HOME/.local/bin" "$HOME/.local/share/applications" "$HOME/.local/share/icons"
    cp -a "$src/." "$APP/"
    cp "$REPO/desktop/icons/octo.png" "$HOME/.local/share/icons/octor-player.png"
    ln -sf "$REPO/scripts/octor-player.sh" "$HOME/.local/bin/octor-player"
    cat > "$HOME/.local/share/applications/octor-player.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Octor Player
Comment=Music player for your Octor server
Exec=$APP/bin/Octo
Icon=octor-player
Categories=AudioVideo;Audio;Player;
StartupWMClass=app-winters-octo-desktop-MainKt
Terminal=false
EOF
    echo "Installed. Run: octor-player" ;;
  *) echo "usage: octor-player [run|dev|install]"; exit 1 ;;
esac
