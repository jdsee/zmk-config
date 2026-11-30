default_left := "/run/media/jdsee/NICENANO"
default_right := "/run/media/jdsee/NICENANO1"

[linux]
flash:
  nix run .#flash

[linux]
flash-main part="left":
  nix run .#flash -- {{part}}

build:
  nix build .#firmware -o result

build-reset:
  nix build .#settings_reset -o result-reset

[linux]
reset left=default_left right=default_right: build-reset
  sudo cp result-reset/zmk.uf2 {{right}}
  sudo cp result-reset/zmk.uf2 {{left}}
  sync

# zmk-nix's flash doesn't support darwin: copy the uf2 to the mounted bootloader
[macos]
flash: build (_copy "left" "result/zmk_left.uf2") (_copy "right" "result/zmk_right.uf2")

[macos]
flash-main part="left": build (_copy part "result/zmk_" + part + ".uf2")

[macos]
reset: build-reset (_copy "left" "result-reset/zmk.uf2") (_copy "right" "result-reset/zmk.uf2")

[macos]
_copy part file:
  #!/usr/bin/env bash
  set -euo pipefail
  sudo -v
  echo "Double-tap reset on the {{part}} half..."
  until [ -d /Volumes/NICENANO ]; do sleep 1; done
  sudo cp -X "{{file}}" /Volumes/NICENANO/ || true
  # the bootloader reboots after the write; unmount first so macOS doesn't warn
  diskutil unmount force /Volumes/NICENANO >/dev/null 2>&1 || true
  while [ -d /Volumes/NICENANO ]; do sleep 1; done
  echo "Flashed {{part}}."

s:
  gh run view $(gh run list --limit 1 --json databaseId -q '.[0].databaseId')
