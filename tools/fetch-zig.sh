#!/usr/bin/env bash
set -euo pipefail

version="0.18.0-dev.828+9da287565"
sha256="c373b28bf1fb56e1b0f5e706b5a984c35503ea4f0fd36638bdd81ea8c4c47095"
triple="x86_64-linux"
name="zig-${triple}-${version}.tar.xz"

dest="${1:-$HOME/.local/zig}"
cache="${XDG_CACHE_HOME:-$HOME/.cache}/arrowlane-zig"
tarball="$cache/$name"

check_sha() {
  if command -v sha256sum >/dev/null 2>&1; then
    echo "${sha256}  $1" | sha256sum -c --status
  elif command -v shasum >/dev/null 2>&1; then
    [[ "$(shasum -a 256 "$1" | awk '{print $1}')" == "$sha256" ]]
  else
    echo "no SHA-256 tool found" >&2
    exit 1
  fi
}

mkdir -p "$cache"
if [[ ! -f "$tarball" ]] || ! check_sha "$tarball"; then
  rm -f "$tarball" "$tarball.part"
  urls=("${ZIG_URL_FIRST:-https://ziglang.org/builds/$name}")
  if [[ "${ZIG_MIRRORS:-list}" != "none" ]]; then
    while IFS= read -r base; do
      [[ -n "$base" ]] && urls+=("${base%/}/$name")
    done < <(curl -fsSL --max-time 30 "https://ziglang.org/download/community-mirrors.txt" 2>/dev/null || true)
  fi
  fetched=0
  for url in "${urls[@]}"; do
    echo "fetch $url"
    if curl -fsSL --max-time 120 "$url" -o "$tarball.part"; then
      if ! check_sha "$tarball.part"; then
        echo "sha256 mismatch for $url" >&2
        rm -f "$tarball.part"
        exit 1
      fi
      mv "$tarball.part" "$tarball"
      fetched=1
      break
    fi
    rm -f "$tarball.part"
  done
  if [[ "$fetched" != "1" ]]; then
    echo "all sources failed for $name" >&2
    exit 1
  fi
else
  echo "cached $tarball"
fi

mkdir -p "$dest"
tar -xJf "$tarball" -C "$dest"
ln -sfn "$dest/zig-${triple}-${version}" "$dest/current"
if [[ "$dest" == "$HOME/.local/zig" ]]; then
  mkdir -p "$HOME/.local/bin"
  ln -sfn "$dest/current/zig" "$HOME/.local/bin/zig"
fi
"$dest/current/zig" version
