# Copyright (c) 2026 Contributors to the Eclipse Foundation
# SPDX-License-Identifier: Apache-2.0

inherit dpkg_rebuild
require recipes-devel/lisa-libcxx/lisa-libcxx_20.1.0+ATfE.src.inc

DEBIAN_SOURCE = "lisa-libcxx"
PROVIDES = "lisa-libcxx-dev lisa-libcxx-test"
DEPENDS:append = " ebclfsa-cmake libclang-rt-20-dev lld-20"

SRC_URI += "file://control file://rules file://0001-disable-baremetal-libunwind.patch file://rtti-exceptions-test/CMakeLists.txt file://rtti-exceptions-test/main.cpp"
S = "${WORKDIR}/lisa-libcxx-20.1.0+git"

do_prepare_build:append() {
    install -m 0644 "${WORKDIR}/control" "${S}/debian/control"
    install -m 0755 "${WORKDIR}/rules" "${S}/debian/rules"
    install -d "${S}/rtti-exceptions-test"
    install -m 0644 "${WORKDIR}/rtti-exceptions-test/CMakeLists.txt" \
        "${S}/rtti-exceptions-test/CMakeLists.txt"
    install -m 0644 "${WORKDIR}/rtti-exceptions-test/main.cpp" \
        "${S}/rtti-exceptions-test/main.cpp"
}
