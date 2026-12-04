#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
HOME_DIR="$ROOT_DIR/public/home"
MEDIA_DIR="$ROOT_DIR/public/media"
INPUT="$HOME_DIR/home.mp4"
MP4_OUTPUT="$MEDIA_DIR/home-desktop.mp4"
WEBM_OUTPUT="$MEDIA_DIR/home-desktop.webm"
POSTER_OUTPUT="$MEDIA_DIR/home-desktop-poster.jpg"
FFMPEG_BIN="${FFMPEG_BIN:-/opt/homebrew/bin/ffmpeg}"

if [[ ! -x "$FFMPEG_BIN" ]]; then
  echo "ffmpeg not found at $FFMPEG_BIN" >&2
  exit 1
fi

if [[ ! -f "$INPUT" ]]; then
  echo "Missing input: $INPUT" >&2
  exit 1
fi

mkdir -p "$MEDIA_DIR"

COMMON_FILTER="scale=1280:-2:flags=lanczos,fps=24,format=yuv420p"

echo "Extracting desktop poster..."
"$FFMPEG_BIN" -y \
  -ss 0.5 \
  -i "$INPUT" \
  -an \
  -map_metadata -1 \
  -map_chapters -1 \
  -frames:v 1 \
  -vf "scale=1280:-2:flags=lanczos" \
  -q:v 5 \
  "$POSTER_OUTPUT"

echo "Building desktop MP4..."
"$FFMPEG_BIN" -y \
  -i "$INPUT" \
  -an \
  -map_metadata -1 \
  -map_chapters -1 \
  -vf "$COMMON_FILTER" \
  -c:v libx264 \
  -preset slow \
  -crf 29 \
  -maxrate 1200k \
  -bufsize 2400k \
  -pix_fmt yuv420p \
  -movflags +faststart \
  "$MP4_OUTPUT"

echo "Building desktop WebM..."
"$FFMPEG_BIN" -y \
  -i "$INPUT" \
  -an \
  -map_metadata -1 \
  -map_chapters -1 \
  -vf "$COMMON_FILTER" \
  -c:v libsvtav1 \
  -preset 7 \
  -crf 44 \
  -b:v 0 \
  "$WEBM_OUTPUT"

echo "Created:"
echo "  $POSTER_OUTPUT"
echo "  $MP4_OUTPUT"
echo "  $WEBM_OUTPUT"
