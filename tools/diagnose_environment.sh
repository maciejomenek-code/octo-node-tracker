#!/usr/bin/env bash
# Read-only OctoWoW client/extension inventory for Octo Node Tracker.
# Does not modify the game, Wine prefix, or configuration.
set -uo pipefail

OCTOWOW_DIR="${OCTOWOW_DIR:-$HOME/Games/Octo-updater/OctoWoW}"
WINEPREFIX_PATH="${WINEPREFIX:-$HOME/Games/octowow/prefix}"

section() { printf '\n===== %s =====\n' "$1"; }
have() { command -v "$1" >/dev/null 2>&1; }

section "Host"
printf 'Date: '; date -Is 2>/dev/null || date
printf 'Kernel: '; uname -srmo 2>/dev/null || uname -a
for cmd in wine wine64 lutris file sha256sum objdump exiftool; do
  if have "$cmd"; then printf '%s: %s\n' "$cmd" "$(command -v "$cmd")"; fi
done
if have wine; then wine --version 2>&1 | head -n 1; fi
if have lutris; then lutris --version 2>&1 | head -n 1; fi

section "Configured paths"
printf 'OCTOWOW_DIR=%s\n' "$OCTOWOW_DIR"
printf 'WINEPREFIX=%s\n' "$WINEPREFIX_PATH"
for path in "$OCTOWOW_DIR" "$WINEPREFIX_PATH"; do
  if [[ -d "$path" ]]; then printf 'Present: %s\n' "$path"; else printf 'Missing: %s\n' "$path"; fi
done

describe_file() {
  local f="$1"
  printf '\n-- %s --\n' "$f"
  if have file; then file "$f"; fi
  if have sha256sum; then sha256sum "$f"; fi
  if have exiftool; then exiftool -s -FileVersion -ProductVersion -ProductName "$f" 2>/dev/null; fi
  if have objdump; then
    objdump -f "$f" 2>/dev/null | sed -n '1,5p'
    objdump -p "$f" 2>/dev/null | grep -E '^(MajorImageVersion|MinorImageVersion|MajorOperatingSystemVersion|MinorOperatingSystemVersion|Time/Date stamp|Subsystem|DLL Name)' | head -n 20 || true
  fi
}

section "Candidate client executables"
declare -a roots=()
[[ -d "$OCTOWOW_DIR" ]] && roots+=("$OCTOWOW_DIR")
[[ -d "$WINEPREFIX_PATH" ]] && roots+=("$WINEPREFIX_PATH")
declare -a executables=()
if (("${#roots[@]}" > 0)); then
  while IFS= read -r -d '' f; do executables+=("$f"); done < <(
    find "${roots[@]}" -maxdepth 6 -type f \( -iname 'wow.exe' -o -iname 'octowow.exe' -o -iname 'turtle-wow.exe' \) -print0 2>/dev/null | sort -zu
  )
fi
if (("${#executables[@]}" == 0)); then
  echo "No matching executable found in configured search roots."
else
  for f in "${executables[@]}"; do describe_file "$f"; done
fi

section "Candidate SuperWoW / Nampower modules"
declare -a modules=()
if (("${#roots[@]}" > 0)); then
  while IFS= read -r -d '' f; do modules+=("$f"); done < <(
    find "${roots[@]}" -maxdepth 7 -type f \( \
      -iname '*superwow*.dll' -o -iname '*nampower*.dll' -o \
      -iname '*superwow*' -o -iname '*nampower*' \
    \) -print0 2>/dev/null | sort -zu
  )
fi
if (("${#modules[@]}" == 0)); then
  echo "No filename matches found. This does not prove the extensions are absent."
else
  for f in "${modules[@]}"; do describe_file "$f"; done
fi

section "Addon directories"
declare -a addon_dirs=()
if (("${#roots[@]}" > 0)); then
  while IFS= read -r -d '' d; do addon_dirs+=("$d"); done < <(
    find "${roots[@]}" -maxdepth 8 -type d -ipath '*/Interface/AddOns' -print0 2>/dev/null | sort -zu
  )
fi
if (("${#addon_dirs[@]}" == 0)); then
  echo "No Interface/AddOns directory found in configured search roots."
else
  for d in "${addon_dirs[@]}"; do
    printf '\n-- %s --\n' "$d"
    find "$d" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' 2>/dev/null | sort | sed -n '1,100p'
  done
fi

section "Wine/Lutris configuration hints"
# Report only paths and launcher references; never print config contents or credentials.
for base in "$HOME/.config/lutris/games" "$HOME/.local/share/lutris/games"; do
  if [[ -d "$base" ]]; then
    grep -RIlE 'OctoWoW|octowow' "$base" --include='*.yml' --include='*.yaml' 2>/dev/null | sed -n '1,30p'
  fi
done

section "End"
echo "Inventory complete. Review paths and send this report back for the Phase 0 compatibility audit."
