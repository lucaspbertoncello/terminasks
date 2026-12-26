#!/usr/bin/env bash
# Makes the package of Debian and Ubuntu from the app that
# `flutter build linux --release` left in build/.
#
# Usage: bash tool/release/linux/build_deb.sh
# The version and the name of the file come from the environment, where
# tool/ci/version.sh put them. The package goes to dist/.

set -euo pipefail

: "${APP_VERSION:?expected the version of the app, found nothing. Run tool/ci/version.sh before}"
: "${FILE_NAME:?expected how the name of the file starts, found nothing. Run tool/ci/version.sh before}"

cd "$(dirname "$0")/../../.."
. tool/release/app_names.sh "$APP_VERSION"

readonly BUNDLE=build/linux/x64/release/bundle
readonly DEB=dist/$FILE_NAME-linux-amd64.deb

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
# What the package puts in the computer, from its root.
tree=$work/tree
program=$tree/opt/$PACKAGE

put_program() {
  mkdir -p "$program" "$tree/usr/bin"
  cp -a "$BUNDLE/." "$program/"
  # The app finds its files by its own place, with the link already followed.
  ln -s "/opt/$PACKAGE/terminasks" "$tree/usr/bin/$PACKAGE"
}

put_menu_entry() {
  local entry=$tree/usr/share/applications/$APPLICATION_ID.desktop icon size
  mkdir -p "${entry%/*}"
  sed -e "s|@TITLE@|$TITLE|" -e "s|@PACKAGE@|$PACKAGE|" \
    -e "s|@APPLICATION_ID@|$APPLICATION_ID|" \
    tool/release/linux/terminasks.desktop > "$entry"
  if grep '@' "$entry"; then
    echo "entry of the menu: expected every name in its place, found the above"
    exit 1
  fi
  for icon in linux/icons/*.png; do
    size=$(basename "$icon" .png)
    install -D -m 644 "$icon" \
      "$tree/usr/share/icons/hicolor/${size}x$size/apps/$APPLICATION_ID.png"
  done
}

# Tells the packages that the program and its own libraries need, by what each
# one of them was linked with. The program that knows it only answers where there
# is the source of a package.
find_dependencies() {
  local source=$work/source found
  mkdir -p "$source/debian"
  printf 'Source: %s\n\nPackage: %s\nArchitecture: amd64\n' \
    "$PACKAGE" "$PACKAGE" > "$source/debian/control"
  found=$(cd "$source" && dpkg-shlibdeps -O "-l$program/lib" \
    "$program/terminasks" "$program"/lib/*.so) || return
  echo "${found#shlibs:Depends=}"
}

write_control() {
  local depends
  depends=$(find_dependencies)
  if [[ $depends != *libgtk-3* ]]; then
    echo "dependencies: expected GTK 3 and others, found '$depends'"
    exit 1
  fi
  mkdir -p "$tree/DEBIAN"
  # The recommended ones keep the key of the copies and play the sounds: the app
  # opens without them.
  cat > "$tree/DEBIAN/control" << END
Package: $PACKAGE
Version: $APP_VERSION
Architecture: amd64
Maintainer: terminasks <noreply@terminasks.invalid>
Depends: $depends
Recommends: libsecret-tools, pulseaudio-utils
Description: Kanban do dia a dia com cara de terminal
END
}

put_program
put_menu_entry
write_control
# Whoever installs it is another user.
chmod -R u=rwX,go=rX "$tree"
mkdir -p dist
dpkg-deb --root-owner-group --build "$tree" "$DEB"
dpkg-deb --info "$DEB"
