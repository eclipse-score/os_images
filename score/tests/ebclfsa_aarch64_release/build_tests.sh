#!/bin/bash
# *******************************************************************************
# Copyright (c) 2026 Contributors to the Eclipse Foundation
#
# See the NOTICE file(s) distributed with this work for additional
# information regarding copyright ownership.
#
# This program and the accompanying materials are made available under the
# terms of the Apache License Version 2.0 which is available at
# https://www.apache.org/licenses/LICENSE-2.0
#
# SPDX-License-Identifier: Apache-2.0
# *******************************************************************************

set -euo pipefail

archive=$(realpath "$1")
output=$(realpath "$2")
linux_source=$(realpath "$3")
shared_source=$(realpath "$4")
musl_source=$(realpath "$5")
lisa_sources=$(realpath "$6")

work=$(mktemp -d "$output/sdk-build.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
tar -xzf "$archive" -C "$work" \
    --exclude='score-image-sdk-trixie-ebclfsa-ebcl-qemuarm64/dev/*'
sdk="$work/score-image-sdk-trixie-ebclfsa-ebcl-qemuarm64"
sh "$sdk/relocate-sdk.sh"

export PATH="$sdk/usr/bin:$PATH"
compiler="$sdk/usr/lib/llvm-20/bin"
libc="$sdk/opt/lisa-libc"
libcxx="$sdk/opt/linux-libcxx"
flags=(
    --target=aarch64-linux-gnu
    --rtlib=compiler-rt
    "--sysroot=$sdk"
    "--gcc-toolchain=$sdk/usr"
    "-resource-dir=$sdk/usr/lib/llvm-20/lib/clang/20"
    -nostdinc
    -isystem "$libc/include"
    -isystem "$sdk/usr/lib/llvm-20/lib/clang/20/include"
    -idirafter "$sdk/usr/aarch64-linux-gnu/include"
    "-B$libc/lib/aarch64-linux-gnu/"
    "-L$libc/lib/aarch64-linux-gnu"
)
cxx_flags=(
    -std=c++17
    -nostdinc++ -nostdlib++
    -isystem "$libcxx/include/c++/v1"
    "-L$libcxx/lib"
)
shared_flags=(
    "-Wl,--dynamic-linker=/opt/lisa-libc/lib/aarch64-linux-gnu/ld-musl-aarch64.so.1"
    "-Wl,--disable-new-dtags"
    "-Wl,-rpath,/opt/linux-libcxx/lib:/opt/lisa-libc/lib/aarch64-linux-gnu"
)

"$compiler/clang++" "${cxx_flags[@]}" "${flags[@]}" \
    "$linux_source" -static -pthread -lc++ -lc++abi -lunwind \
    -o "$output/linux-libcxx-test"
"$compiler/clang++" "${cxx_flags[@]}" "${flags[@]}" "${shared_flags[@]}" \
    "$shared_source" -Wl,--as-needed -lc++ -lc++abi -lunwind \
    -o "$output/linux-libcxx-test-shared"
"$compiler/clang" "${flags[@]}" "${shared_flags[@]}" \
    "$musl_source" -o "$output/linux-libcxx-musl-shared-test"

export TOOLCHAIN_BASE="$sdk/usr/share/cmake/ebclfsa/toolchain"
"$sdk/usr/bin/cmake" -S "$lisa_sources" -B "$work/lisa-build" \
    "-DCMAKE_TOOLCHAIN_FILE=$TOOLCHAIN_BASE/compositions/toolchain-clang-hi-arm64.cmake" \
    "-DCMAKE_SYSROOT=$sdk"
"$sdk/usr/bin/cmake" --build "$work/lisa-build"
cp "$work/lisa-build/lisa-libcxx-rtti-exceptions-test" "$output/"
