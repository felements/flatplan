#!/usr/bin/env bash
# Builds the companion font FlatPlan draws Cyrillic and Georgian text in:
# Google Sans, cut down to what Outfit lacks.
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
# Needs curl and Python 3 with fontTools (pip install fonttools); built with
# fontTools 4.61.1. The same fontTools gives the same bytes: no timestamp is
# written.
# Usage: tool/fonts/build_companion.sh

set -euo pipefail

# google/fonts commit the source is taken from (pinned, so a rebuild gives the
# same file).
GOOGLE_FONTS_COMMIT=d4eb04601981780781306966afb88e876652bab4
SOURCE_DIR="https://raw.githubusercontent.com/google/fonts/${GOOGLE_FONTS_COMMIT}/ofl/googlesans"

# Combining accents (a stress mark on a Cyrillic vowel stays on its letter),
# what Google Sans has of Cyrillic and Cyrillic Supplement, Georgian
# (Mkhedruli) and Georgian Mtavruli, and the signs Outfit lacks: ₴ ₺ ₽ ₾ №.
UNICODES="U+0300-0308,U+0400-052F,U+10D0-10FF,U+1C90-1CBF,U+20B4,U+20BA,U+20BD,U+20BE,U+2116"

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OUTFIT="${ROOT}/assets/fonts/Outfit-VariableFont_wght.ttf"
FONT_OUT="${ROOT}/assets/fonts/GoogleSans-Companion-VariableFont_wght.ttf"
LICENSE_OUT="${ROOT}/assets/fonts/OFL-GoogleSans.txt"

WORK="$(mktemp -d)"
trap 'rm -rf "${WORK}"' EXIT

curl -sSfL -o "${WORK}/source.ttf" "${SOURCE_DIR}/GoogleSans%5BGRAD,opsz,wght%5D.ttf"
curl -sSfL -o "${WORK}/OFL.txt" "${SOURCE_DIR}/OFL.txt"

# The source's weight axis is already 400-700, the weights the app uses; keep
# it variable and pin the other axes to their defaults.
python3 -m fontTools.varLib.instancer "${WORK}/source.ttf" \
  wght=400:700 GRAD=0 opsz=18 \
  --no-recalc-timestamp \
  --output="${WORK}/weights.ttf"

python3 -m fontTools.subset "${WORK}/weights.ttf" \
  --unicodes="${UNICODES}" \
  --layout-features='*' \
  --name-IDs='*' \
  --notdef-outline \
  --recalc-bounds \
  --output-file="${WORK}/subset.ttf"

# Give the companion Outfit's line metrics. A line holding both fonts is as
# tall as the taller ascent plus the deeper descent of the two, so with Google
# Sans's own (966 / -286) a Cyrillic or Georgian heading came out up to 2 px
# taller than a Latin one. The kept glyphs fit inside Outfit's metrics; the
# Windows clipping box still covers every glyph.
python3 - "${WORK}/subset.ttf" "${OUTFIT}" "${WORK}/companion.ttf" <<'PY'
import sys
from fontTools.ttLib import TTFont

companion = TTFont(sys.argv[1], recalcTimestamp=False)
outfit = TTFont(sys.argv[2])
if companion["head"].unitsPerEm != outfit["head"].unitsPerEm:
    sys.exit("units per em differ; scale the metrics before copying them")

hhea, os2 = companion["hhea"], companion["OS/2"]
hhea.ascent, hhea.descent, hhea.lineGap = (
    outfit["hhea"].ascent, outfit["hhea"].descent, outfit["hhea"].lineGap)
os2.sTypoAscender, os2.sTypoDescender, os2.sTypoLineGap = (
    outfit["OS/2"].sTypoAscender, outfit["OS/2"].sTypoDescender,
    outfit["OS/2"].sTypoLineGap)
os2.usWinAscent = max(outfit["OS/2"].usWinAscent, companion["head"].yMax)
os2.usWinDescent = max(outfit["OS/2"].usWinDescent, -companion["head"].yMin)
companion.save(sys.argv[3])
PY

mv "${WORK}/companion.ttf" "${FONT_OUT}"
mv "${WORK}/OFL.txt" "${LICENSE_OUT}"
echo "Wrote ${FONT_OUT} ($(wc -c < "${FONT_OUT}") bytes) and ${LICENSE_OUT}"
