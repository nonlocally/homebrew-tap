#!/bin/sh
# Update Formula/nlprop.rb with the exact release archive URL and SHA256 for a
# tagged release of public nonlocally/agent-plugins.
#
# Usage:
#   scripts/update-nlprop-formula.sh [v0.10.0]
#   scripts/update-nlprop-formula.sh --tarball /path/to/v0.10.0.tar.gz v0.10.0
#   scripts/update-nlprop-formula.sh --sha256 <64-hex> v0.10.0
#   scripts/update-nlprop-formula.sh --dry-run [v0.10.0]
set -eu

REPO="nonlocally/agent-plugins"
DEFAULT_TAG="v0.10.0"

usage() {
  cat >&2 <<'EOF'
Usage: scripts/update-nlprop-formula.sh [options] [tag]

Fetch a tagged release tarball from https://github.com/nonlocally/agent-plugins,
verify that it ships skills/compute/scripts/{nlprop,nlprop-api,save-compute-key},
compute its SHA256, and update Formula/nlprop.rb.

Options:
  --sha256 <hex>      Use an already-verified 64-char lowercase hex SHA256
  --tarball <path>    Verify and hash a local .tar.gz instead of downloading
  --dry-run           Show planned URL, SHA256, and diff without writing changes
  -h, --help          Show this help
EOF
}

tag=""
explicit_sha256=""
local_tarball=""
dry_run=0

while [ $# -gt 0 ]; do
  case "$1" in
    --sha256)
      shift
      [ $# -gt 0 ] || { echo "error: --sha256 requires a value" >&2; exit 2; }
      explicit_sha256=$1
      ;;
    --tarball)
      shift
      [ $# -gt 0 ] || { echo "error: --tarball requires a path" >&2; exit 2; }
      local_tarball=$1
      ;;
    --dry-run)
      dry_run=1
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    -*)
      echo "error: unknown option: $1" >&2
      usage
      exit 2
      ;;
    *)
      if [ -n "$tag" ]; then
        echo "error: unexpected extra argument: $1" >&2
        usage
        exit 2
      fi
      tag=$1
      ;;
  esac
  shift
done

if [ -n "$explicit_sha256" ] && [ -n "$local_tarball" ]; then
  echo "error: --sha256 and --tarball cannot be used together" >&2
  exit 2
fi

tag="${tag:-$DEFAULT_TAG}"
case "$tag" in
  v*) ;;
  *) tag="v$tag" ;;
esac

if ! printf '%s\n' "$tag" | grep -Eq '^v[0-9]+\.[0-9]+\.[0-9]+([.-][0-9A-Za-z.-]+)?$'; then
  echo "error: invalid release tag '$tag' (expected e.g. v0.10.0)" >&2
  exit 2
fi

SCRIPT_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT=$(CDPATH='' cd -- "$SCRIPT_DIR/.." && pwd)
FORMULA="$REPO_ROOT/Formula/nlprop.rb"

if [ ! -f "$FORMULA" ]; then
  echo "error: formula not found at $FORMULA" >&2
  exit 1
fi

url="https://github.com/$REPO/archive/refs/tags/$tag.tar.gz"
tmpdir=""
cleanup() {
  if [ -n "$tmpdir" ] && [ -d "$tmpdir" ]; then
    rm -rf "$tmpdir"
  fi
}
trap cleanup EXIT INT TERM

compute_sha256() {
  if command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$1" | awk '{print $1}'
  elif command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  else
    echo "error: neither shasum nor sha256sum found on PATH" >&2
    exit 1
  fi
}

verify_tarball_contents() {
  tar_path=$1
  listing=$(tar -tzf "$tar_path")
  for script in nlprop nlprop-api save-compute-key; do
    if ! printf '%s\n' "$listing" | grep -Eq "^[^/]+/skills/compute/scripts/$script\$"; then
      echo "error: tarball $tar_path is missing skills/compute/scripts/$script" >&2
      exit 1
    fi
  done
}

if [ -n "$explicit_sha256" ]; then
  sha256=$(printf '%s' "$explicit_sha256" | tr '[:upper:]' '[:lower:]')
else
  if [ -n "$local_tarball" ]; then
    if [ ! -f "$local_tarball" ]; then
      echo "error: tarball not found: $local_tarball" >&2
      exit 1
    fi
    tarball="$local_tarball"
  else
    tmpdir=$(mktemp -d "${TMPDIR:-/tmp}/nlprop-formula.XXXXXX")
    tarball="$tmpdir/$tag.tar.gz"
    echo "Fetching $url ..." >&2
    curl -fsSL --proto '=https' --tlsv1.2 --output "$tarball" "$url"
  fi
  verify_tarball_contents "$tarball"
  sha256=$(compute_sha256 "$tarball" | tr '[:upper:]' '[:lower:]')
fi

if ! printf '%s\n' "$sha256" | grep -Eq '^[0-9a-f]{64}$'; then
  echo "error: invalid SHA256 '$sha256' (expected 64 lowercase hex characters)" >&2
  exit 1
fi

tmpdir="${tmpdir:-$(mktemp -d "${TMPDIR:-/tmp}/nlprop-formula.XXXXXX")}"
rendered="$tmpdir/nlprop.rb"

ruby -e '
  src = File.read(ARGV[0])
  url = ARGV[1]
  sha = ARGV[2]

  url_re = /^  url ".*"$/
  sha_re = /^  sha256 ".*"$/
  raise "expected exactly one url line" unless src.scan(url_re).length == 1
  raise "expected exactly one sha256 line" unless src.scan(sha_re).length == 1

  out = src.sub(url_re, %(  url "#{url}"))
  out = out.gsub(/^  # Pending .*tag on nonlocally\/agent-plugins\.\n/, "")
  out = out.gsub(/^  # Run `scripts\/update-nlprop-formula\.sh .*` once tagged to fill the exact SHA256\.\n/, "")
  out = out.sub(sha_re, %(  sha256 "#{sha}"))

  File.write(ARGV[3], out)
' "$FORMULA" "$url" "$sha256" "$rendered"

echo "Tag:    $tag"
echo "URL:    $url"
echo "SHA256: $sha256"

if [ "$dry_run" -eq 1 ]; then
  diff -u "$FORMULA" "$rendered" || true
  exit 0
fi

mv "$rendered" "$FORMULA"
ruby -c "$FORMULA"

if command -v brew >/dev/null 2>&1; then
  brew style "$FORMULA"
fi
