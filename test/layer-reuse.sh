#!/usr/bin/env bash
# Reports the size of the layers that a consumer of the image OLD already has when it pulls the image
# NEW, and the size of the layers that it must download. The report goes to the job summary. It is
# report-only: a change of a base image or of the apt packages changes layers with good reason.
# Usage: test/layer-reuse.sh OLD NEW PLATFORM, for example
#   test/layer-reuse.sh ghcr.io/dan-petty/devtools:1.20.10 ghcr.io/dan-petty/devtools:1.20.11 linux/amd64
set -euo pipefail

old=$1 new=$2 platform=$3

# The digest and the compressed size of each layer of one platform. The reference names a manifest
# list or the manifest of one platform.
layers() {
  local manifest digest
  manifest=$(docker buildx imagetools inspect --raw "$1")
  digest=$(jq -r --arg platform "$platform" \
    '.manifests[]? | select("\(.platform.os)/\(.platform.architecture)" == $platform) | .digest' <<< "$manifest")
  if [ -n "$digest" ]; then
    manifest=$(docker buildx imagetools inspect --raw "$(repository "$1")@$digest")
  fi
  jq -c '[.layers[] | {digest, size}] | unique_by(.digest)' <<< "$manifest"
}

# The reference with no tag and no digest. A colon before the last slash is the port of a registry.
repository() {
  local name=${1%@*}
  case ${name##*/} in
    *:*) name=${name%:*} ;;
  esac
  echo "$name"
}

old_layers=$(layers "$old")
new_layers=$(layers "$new")
jq -rn --argjson old "$old_layers" --argjson new "$new_layers" --arg name "$old" --arg platform "$platform" '
  def mb: (. / 1e6 | round | tostring) + " MB";
  ($old | map(.digest)) as $have
  | ($new | map(select(.digest | IN($have[])))) as $reused
  | ($new | map(select(.digest | IN($have[]) | not))) as $changed
  | "Layers that a consumer of \($name) has already (\($platform)): "
    + "\($reused | length) of \($new | length), \($reused | map(.size) | add // 0 | mb). "
    + "Layers to download: \($changed | length), \($changed | map(.size) | add // 0 | mb)."
' | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"
