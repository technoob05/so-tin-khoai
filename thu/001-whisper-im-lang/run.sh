#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
: "${MODEL:?MODEL=path to ggml-large-v3-turbo.bin}"
: "${VAD:?VAD=path to ggml-silero-v5.1.2.bin}"
shopt -s nullglob
fixtures=(am-thanh/*.wav)
if [[ -z "${fixtures[0]+present}" ]]; then
  printf '%s\n' "No input fixtures found in am-thanh/" >&2
  exit 2
fi

# TSV keys must remain reversible and single-line. Reject before invoking a model.
for f in "${fixtures[@]}"; do
  if [[ ! -f "$f" || "$f" == *$'\t'* || "$f" == *$'\r'* || "$f" == *$'\n'* ]]; then
    printf '%s\n' 'Invalid WAV fixture path (not a regular file or contains a TSV delimiter)' >&2
    exit 2
  fi
done

# A failed run must never look like a complete or empty successful result.
# Buffer stdout until every invocation and its formatting pipeline succeeds.
result=$(mktemp "${TMPDIR:-/tmp}/so-tin-khoai.XXXXXX")
trap 'rm -f "$result"' EXIT

for mode in mac-dinh tat-moc-gio bat-bo-loc; do
  case $mode in
    mac-dinh) extra=();;
    tat-moc-gio) extra=(-nt);;
    bat-bo-loc) extra=(--vad --vad-model "$VAD");;
  esac
  for lang in vi en; do
    for f in "${fixtures[@]}"; do
      if text=$(whisper-cli -m "$MODEL" -l "$lang" -np ${extra[@]+"${extra[@]}"} "$f" | tr '\n\t\r' '   ' | sed 's/\[[0-9:.]* --> [0-9:.]*\]//g;s/  */ /g;s/^ *//;s/ *$//'); then
        :
      else
        status=$?
        printf 'Run failed: %s / %s / %s (exit %s)\n' "$mode" "$lang" "$f" "$status" >&2
        exit "$status"
      fi
      printf '%s\t%s\t%s\t%s\n' "$mode" "$lang" "$(basename "$f" .wav)" "[$text]" >> "$result"
    done
  done
done
cat "$result"
