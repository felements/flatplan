#!/usr/bin/env bash
# Builds the companion font FlatPlan draws Cyrillic and Georgian text in:
# Google Sans, cut down to what Outfit lacks and to the weights the app uses.
#
#   assets/fonts/GoogleSans-Companion-VariableFont_wght.ttf
#   assets/fonts/OFL-GoogleSans.txt   (its licence, shipped with the app)
#
# Outfit draws Latin letters and every digit; the theme lists Google Sans in
# fontFamilyFallback (lib/src/app_fonts.dart), so it draws only the
# characters below. A language in a script neither font covers: add the
# script's range to UNICODES, run this script, and add the letters to the
# coverage test in test/app_fonts_test.dart.
#
# Needs curl and Python 3 with fontTools (pip install fonttools).
# Usage: tool/fonts/build_companion.sh

set -euo pipefail

# google/fonts commit the source is taken from (pinned, so a rebuild gives the
# same file).
GOOGLE_FONTS_COMMIT=d4eb04601981780781306966afb88e876652bab4
SOURCE_DIR="https://raw.githubusercontent.com/google/fonts/${GOOGLE_FONTS_COMMIT}/ofl/googlesans"

# Cyrillic and Cyrillic Supplement, Georgian and Georgian Mtavruli, and the
# signs Outfit lacks: ₴ ₺ ₽ ₾ №.
UNICODES="U+0400-052F,U+10A0-10FF,U+1C90-1CBF,U+20B4,U+20BA,U+20BD,U+20BE,U+2116"

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
FONT_OUT="${ROOT}/assets/fonts/GoogleSans-Companion-VariableFont_wght.ttf"
LICENSE_OUT="${ROOT}/assets/fonts/OFL-GoogleSans.txt"

WORK="$(mktemp -d)"
trap 'rm -rf "${WORK}"' EXIT

curl -sSfL -o "${WORK}/source.ttf" "${SOURCE_DIR}/GoogleSans%5BGRAD,opsz,wght%5D.ttf"
curl -sSfL -o "${LICENSE_OUT}" "${SOURCE_DIR}/OFL.txt"

# Keep weight variable over the range the app uses; pin the other axes to
# their defaults.
python3 -m fontTools.varLib.instancer "${WORK}/source.ttf" \
  wght=400:700 GRAD=0 opsz=18 \
  --output="${WORK}/weights.ttf"

python3 -m fontTools.subset "${WORK}/weights.ttf" \
  --unicodes="${UNICODES}" \
  --layout-features='*' \
  --name-IDs='*' \
  --notdef-outline \
  --output-file="${FONT_OUT}"

echo "Wrote ${FONT_OUT} ($(wc -c < "${FONT_OUT}") bytes) and ${LICENSE_OUT}"
