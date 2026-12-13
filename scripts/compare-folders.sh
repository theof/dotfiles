#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 2 ]]; then
    echo "Usage: $0 <dirty-folder> <ref-folder>" >&2
    exit 1
fi

[[ -d "$1" && -d "$2" ]] || {
    echo "Error: both arguments must be existing directories." >&2
    exit 1
}

A="$(cd -- "$1" && pwd -P)"
B="$(cd -- "$2" && pwd -P)"
FOUND="$A/found"

# Prevent accidental comparison of overlapping folders.
if [[ "$A" == "$B" || "$A/" == "$B/"* || "$B/" == "$A/"* ||
      "$A" == "/" || "$B" == "/" ]]; then
    echo "Error: A and B must be separate, non-nested directories." >&2
    exit 1
fi

mkdir -p "$FOUND"

# Whitelist paths or shell patterns, relative to folder A.
WHITELIST=(
    "found"
    "PIONEER"
    "_Serato_"
    "System Volume Information"
	".Trash-1000"
)

is_whitelisted() {
    local current="$1"
    local pattern

    # Check the path and each parent directory.
    while :; do
        for pattern in "${WHITELIST[@]}"; do
            [[ "$current" == $pattern ]] && return 0
        done

        [[ "$current" == */* ]] || break
        current="${current%/*}"
    done

    return 1
}

# Process deepest paths first, safely handling spaces and unusual filenames.
while IFS= read -r -d '' path; do
    rel="${path#"$A"/}"

    # Never process the found folder or anything already inside it.
    [[ "$rel" == "found" || "$rel" == found/* ]] && continue

    # Leave whitelisted files, directories, and their contents untouched.
    is_whitelisted "$rel" && continue

    target="$B/$rel"

    # If the same relative path exists in B, leave it alone.
    # -L also recognizes symbolic links, including dangling ones.
    if [[ -e "$target" || -L "$target" ]]; then
        continue
    fi

    destination="$FOUND/$rel"

    if [[ -d "$path" && ! -L "$path" ]]; then
        # Preserve empty directories that don't exist in B.
        if [[ -z "$(find "$path" -mindepth 1 -maxdepth 1 -print -quit)" ]]; then
            mkdir -p "$destination"
            rmdir "$path"
        fi
    else
        # Move the unmatched file or symbolic link.
        mkdir -p "$(dirname "$destination")"
        mv "$path" "$destination"
        printf 'Moved: %s\n' "$rel"
    fi
done < <(find "$A" -mindepth 1 -depth -print0)

echo "Done. Unmatched items are in: $FOUND"
