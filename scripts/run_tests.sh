#!/bin/zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
BUILD_DIR="$ROOT_DIR/.build/manual-tests"
TEST_BINARY="$BUILD_DIR/SuffixPolishingCoreTests"

cd "$ROOT_DIR"
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"
export TMPDIR="$BUILD_DIR/tmp"
mkdir -p "$TMPDIR"

swiftc \
  -j 1 \
  -Onone \
  -enable-testing \
  -parse-as-library \
  -emit-module \
  -emit-module-path "$BUILD_DIR/SuffixPolishingCore.swiftmodule" \
  -emit-library \
  -static \
  -module-name SuffixPolishingCore \
  Sources/SuffixPolishingCore/*.swift \
  -o "$BUILD_DIR/libSuffixPolishingCore.a"

swiftc \
  -j 1 \
  -Onone \
  -I "$BUILD_DIR" \
  -L "$BUILD_DIR" \
  -lSuffixPolishingCore \
  Tests/SuffixPolishingCoreTests/SuffixRenamerTests.swift \
  Tests/SuffixPolishingCoreTests/main.swift \
  -o "$TEST_BINARY"

"$TEST_BINARY"
