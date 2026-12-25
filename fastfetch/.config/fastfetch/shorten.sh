#!/usr/bin/env bash

value="$1"
color="${2:-255,255,255}"

if [ "${#value}" -gt 15 ]; then
  value="${value:0:12}..."
fi

IFS=',' read -r r g b <<<"$color"

printf '\033[38;2;%s;%s;%sm%s\033[0m\n' "$r" "$g" "$b" "$value"
