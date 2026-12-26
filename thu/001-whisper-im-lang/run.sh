#!/bin/bash
set -eu
cd "$(dirname "$0")"
: "${MODEL:?MODEL=path to ggml-large-v3-turbo.bin}"
: "${VAD:?VAD=path to ggml-silero-v5.1.2.bin}"
for mode in mac-dinh tat-moc-gio bat-bo-loc; do
  case $mode in
    mac-dinh) extra=();;
    tat-moc-gio) extra=(-nt);;
    bat-bo-loc) extra=(--vad --vad-model "$VAD");;
  esac
  for lang in vi en; do
    for f in am-thanh/*.wav; do
      text=$(whisper-cli -m "$MODEL" -l "$lang" -np ${extra[@]+"${extra[@]}"} "$f" 2>/dev/null | tr '\n' ' ' | sed 's/\[[0-9:.]* --> [0-9:.]*\]//g;s/  */ /g;s/^ *//;s/ *$//')
      printf '%s\t%s\t%s\t%s\n' "$mode" "$lang" "$(basename "$f" .wav)" "[$text]"
    done
  done
done
