#!/bin/bash

set -euo pipefail

OUTPUT_DIR="output"

echo "Building release binaries with SwiftPM..."
BIN_DIR=$(swift build -c release --show-bin-path)

if [ -d "$OUTPUT_DIR" ]; then
    echo "Remove output directory"
    rm -rf "$OUTPUT_DIR"
fi

echo "Create output directory [$OUTPUT_DIR]"
mkdir -p "$OUTPUT_DIR"

cp "$BIN_DIR/wallpapper" "$OUTPUT_DIR/"
cp "$BIN_DIR/wallpapper-exif" "$OUTPUT_DIR/"

echo "Binaries copied to [$OUTPUT_DIR]"
