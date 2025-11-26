#!/usr/bin/env bash
set -euo pipefail

# Runs the modular playbook, optionally filtering tools via comma list.

SCRIPT_DIR="$(cd -- "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLAYBOOK="$SCRIPT_DIR/main.yml"

TOOLS_ARG="$(echo "${1:-}" | xargs)"

if [[ -z "$TOOLS_ARG" ]]; then
  ansible-playbook "$PLAYBOOK"
  exit 0
fi

# Special case: "all" -> rely on playbook default (all tools)
if [[ "${TOOLS_ARG,,}" == "all" ]]; then
  ansible-playbook "$PLAYBOOK"
  exit 0
fi

# Convert comma-separated list (docker,nodejs,aws_cli) to JSON array.
IFS=',' read -ra RAW_TOOLS <<< "$TOOLS_ARG"
TOOLS_JSON="["
for tool in "${RAW_TOOLS[@]}"; do
  clean_tool="$(echo "$tool" | xargs)"
  [[ -z "$clean_tool" ]] && continue
  [[ "$TOOLS_JSON" != "[" ]] && TOOLS_JSON+=","
  TOOLS_JSON+="\"$clean_tool\""
done
TOOLS_JSON+="]"

if [[ "$TOOLS_JSON" == "[]" ]]; then
  echo "No valid tools provided. Example usage: $0 docker,nodejs" >&2
  exit 1
fi

ansible-playbook "$PLAYBOOK" -e "install_tools=${TOOLS_JSON}"

