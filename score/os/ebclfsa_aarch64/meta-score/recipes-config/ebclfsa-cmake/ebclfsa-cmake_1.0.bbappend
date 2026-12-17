# Copyright (c) 2026 Contributors to the Eclipse Foundation
# SPDX-License-Identifier: Apache-2.0

do_install:append() {
    toolchain_file="${D}/usr/share/cmake/ebclfsa/toolchain/features/musl-clang.cmake"
    grep -Fq '    -fno-exceptions' "$toolchain_file"
    grep -Fq '    -fno-rtti' "$toolchain_file"
    sed -i \
        -e '/^[[:space:]]*-fno-exceptions[[:space:]]*\\[[:space:]]*$/d' \
        -e '/^[[:space:]]*-fno-rtti[[:space:]]*\\[[:space:]]*$/d' \
        "$toolchain_file"
    if grep -Eq -- '-fno-(exceptions|rtti)' "$toolchain_file"; then
        bbfatal "Failed to enable RTTI and exceptions in $toolchain_file"
    fi
}
