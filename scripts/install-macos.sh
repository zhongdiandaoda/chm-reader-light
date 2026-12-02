#!/usr/bin/env bash
set -euo pipefail

root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root_dir"

arch="${1:-arm64}"
if [[ "$arch" != "arm64" ]]; then
  printf "Usage: %s [arm64]\n" "$0" >&2
  exit 2
fi
profile="${2:-local}"
case "$profile" in
  local) app_name="CHMReaderLight Local" ;;
  release) app_name="CHMReaderLight" ;;
  *) printf "Usage: %s [arm64] [local|release]\n" "$0" >&2; exit 2 ;;
esac
app_path="$root_dir/dist/$app_name-darwin-$arch/$app_name.app"
target_path="/Applications/$app_name.app"

"$root_dir/scripts/package-macos.sh" "$arch" "$profile"

install_action="安装"
if [[ -d "$target_path" ]]; then
  install_action="升级"
  printf "检测到已有应用，正在升级: %s\n" "$target_path"
  backup_dir="$(mktemp -d "$root_dir/dist/installed-app-backup.XXXXXX")"
  mv "$target_path" "$backup_dir/$app_name.app"
  printf "旧版本已备份到: %s\n" "$backup_dir/$app_name.app"
fi

ditto "$app_path" "$target_path"
codesign --verify --deep --strict "$target_path"

# Keep local build/backup bundles in archives so macOS does not list them
# alongside the installed copy in Apps.
archive_local_bundle() {
  local bundle_path="$1"
  local archive_path="$2"
  local archive_dir
  archive_dir="$(mktemp -d "$root_dir/dist/.local-archive.XXXXXX")"
  if ! ditto -c -k --sequesterRsrc --keepParent "$bundle_path" "$archive_dir/app.zip" ||
     ! unzip -tq "$archive_dir/app.zip"; then
    rm -rf "$archive_dir"
    printf "Unable to archive local bundle: %s\n" "$bundle_path" >&2
    return 1
  fi
  mv "$archive_dir/app.zip" "$archive_path"
  rmdir "$archive_dir"
  /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -u "$bundle_path" ||
    printf "Could not unregister archived local bundle: %s\n" "$bundle_path" >&2
  rm -rf "$bundle_path"
}

if [[ "$profile" == "local" ]]; then
  archive_local_bundle "$app_path" "$root_dir/dist/CHMReaderLight-Local-mac-$arch.zip"
  if [[ -n "${backup_dir:-}" ]]; then
    archive_local_bundle "$backup_dir/$app_name.app" "$backup_dir/$app_name.zip"
  fi
fi

printf "已%s到: %s\n" "$install_action" "$target_path"
printf "如果系统提示无法打开，请在 Finder 中右键应用并选择“打开”。\n"
