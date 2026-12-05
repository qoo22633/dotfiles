#!/bin/bash
set -euo pipefail

terminal='Ghostty'
config_file="$HOME/.aerospace-terminal"

if [[ -f "$config_file" ]]; then
    terminal="$(< "$config_file")"
fi

exec open -a "${terminal:-Ghostty}"
