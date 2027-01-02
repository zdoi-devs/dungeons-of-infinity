#!/bin/sh
# GameMaker runs this before every build on macOS and Linux.
# It copies the VERSION macro to resources/app/manifests/app_version.txt.
# Keep it in step with pre_build_step.bat, which does the same on Windows.

game_dir=$(cd "$(dirname "$0")" && pwd)
macros_file="$game_dir/scripts/define_global_macros/define_global_macros.gml"
version_file="$game_dir/../resources/app/manifests/app_version.txt"

version=$(sed -n 's/^#macro VERSION "\([^"]*\)".*/\1/p' "$macros_file")

# A problem here only prints a warning, so it never stops the build.
if [ -z "$version" ]; then
  echo "WARNING: VERSION not found, app_version.txt was not updated"
elif [ ! -f "$version_file" ]; then
  echo "WARNING: app_version.txt not found, it was not updated"
elif [ "$(cat "$version_file")" != "$version" ]; then
  echo "$version" > "$version_file" && echo "app_version.txt is now $version"
fi

exit 0
