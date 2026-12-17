# Copyright (c) 2026 Contributors to the Eclipse Foundation
# SPDX-License-Identifier: Apache-2.0

DESCRIPTION = "Builds a test application with the EBcLfSA high-integrity CMake toolchain."
LICENSE = "Apache-2.0"
MAINTAINER = "Eclipse S-CORE contributors <score-dev@eclipse.org>"
DEBIAN_SECTION = "devel"
DEBIAN_COMPAT = "13"
DEBIAN_DEPENDS = "lisa-libcxx-dev"
DEPENDS = " \
    clang-20 \
    cmake \
    ebclfsa-cmake \
    libclang-20-dev \
    libclang-rt-20-dev \
    lisa-libc-dev \
    lisa-libcxx-dev \
    lld-20 \
    llvm-20 \
    llvm-20-dev \
"
DEBIAN_BUILD_DEPENDS = " \
    clang-20:native, \
    cmake, \
    ebclfsa-cmake, \
    libclang-20-dev:native, \
    libclang-rt-20-dev:arm64, \
    lisa-libc-dev, \
    lisa-libcxx-dev, \
    lld-20:native, \
    llvm-20-dev:native, \
    llvm-20:native \
"
DPKG_ARCH = "arm64"
SRC_URI = " \
    file://CMakeLists.txt;subdir=${P} \
    file://main.cpp;subdir=${P} \
"

inherit dpkg-raw

do_install() {
    :
}

do_prepare_build:append() {
    cat >> "${S}/debian/rules" <<'EOF'

override_dh_auto_configure:
	mkdir -p test-sysroot/opt
	ln -sfn /usr test-sysroot/usr
	ln -sfn /opt/lisa-libc test-sysroot/opt/lisa-libc
	ln -sfn /opt/lisa-libcxx test-sysroot/opt/lisa-libcxx
	TOOLCHAIN_BASE=/usr/share/cmake/ebclfsa/toolchain cmake -S . -B build \
		-DCMAKE_TOOLCHAIN_FILE=/usr/share/cmake/ebclfsa/toolchain/compositions/toolchain-clang-hi-arm64.cmake \
		-DCMAKE_SYSROOT=$(CURDIR)/test-sysroot

override_dh_auto_build:
	cmake --build build

override_dh_auto_install:
	install -d debian/lisa-libcxx-test/usr/bin
	install -m 0755 build/lisa-libcxx-rtti-exceptions-test \
		debian/lisa-libcxx-test/usr/bin/lisa-libcxx-rtti-exceptions-test
EOF
}
