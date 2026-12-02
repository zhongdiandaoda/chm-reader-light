#!/usr/bin/env bash
set -euo pipefail

root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
arch="${1:-}"
output_dir="${2:-$root_dir}"

case "$arch" in
  arm64) ;;
  *) printf "Usage: %s <arm64> [output-directory]\n" "$0" >&2; exit 2 ;;
esac

artifact_base="CHMReaderLight-mac-$arch"
app_path="$root_dir/dist/CHMReaderLight-darwin-$arch/CHMReaderLight.app"
resolved_output_dir="$(mkdir -p "$output_dir" && cd "$output_dir" && pwd)"
release_files=("$artifact_base.zip" "$artifact_base.zip.sha256" "$artifact_base.dmg" "$artifact_base.dmg.sha256")
for file_name in "${release_files[@]}"; do
  if [[ -e "$resolved_output_dir/$file_name" ]]; then
    printf "Refusing to overwrite an existing release artifact or checksum: %s\n" "$resolved_output_dir/$file_name" >&2
    exit 1
  fi
done

work_dir="$(mktemp -d "$resolved_output_dir/.release-$arch.XXXXXX")"
published_files=()
publication_complete=0
cleanup() {
  if [[ "$publication_complete" != "1" && "${#published_files[@]}" -gt 0 ]]; then
    for file_path in "${published_files[@]}"; do rm -f "$file_path"; done
  fi
  rm -rf "$work_dir"
}
trap cleanup EXIT

"$root_dir/scripts/package-macos.sh" "$arch"
ditto -c -k --sequesterRsrc --keepParent "$app_path" "$work_dir/$artifact_base.zip"
"$root_dir/scripts/check-macos-release-bundle.sh" "$work_dir/$artifact_base.zip" "$arch"

mkdir "$work_dir/dmg-root"
ditto "$app_path" "$work_dir/dmg-root/CHMReaderLight.app"
ln -s /Applications "$work_dir/dmg-root/Applications"
hdiutil create -volname CHMReaderLight -srcfolder "$work_dir/dmg-root" \
  -fs HFS+ -format UDZO "$work_dir/$artifact_base.dmg"
"$root_dir/scripts/check-macos-release-bundle.sh" "$work_dir/$artifact_base.dmg" "$arch"

for extension in zip dmg; do
  artifact_name="$artifact_base.$extension"
  artifact_sha256="$(shasum -a 256 "$work_dir/$artifact_name" | awk '{ print $1 }')"
  printf "%s  %s\n" "$artifact_sha256" "$artifact_name" > "$work_dir/$artifact_name.sha256"
done
node "$root_dir/scripts/check-release-artifacts.js" "$work_dir"

for file_name in "${release_files[@]}"; do
  # A hard link publishes without replacing a file created by a concurrent run.
  ln "$work_dir/$file_name" "$resolved_output_dir/$file_name"
  published_files+=("$resolved_output_dir/$file_name")
  printf "Generated release file: %s\n" "$resolved_output_dir/$file_name"
done
publication_complete=1
