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

load("@score_itf//:defs.bzl", "py_itf_test")
load("//score/common/qemu:qemu_config.bzl", "qemu_config")
load("//score/os/ebclfsa_aarch64_prebuild:defs.bzl", "img_ebclfsa_extract")

_RELEASE = "//score/os/ebclfsa_aarch64:release/ebcl-qemuarm64/"

_SOURCES = "//score/os/ebclfsa_aarch64:meta-score/recipes-devel/"

img_ebclfsa_extract(
    name = "release",
    archive = _RELEASE + "score-image-trixie-ebclfsa-ebcl-qemuarm64.tar.gz",
)

qemu_config(
    name = "qemu_config",
    out = "qemu_config.json",
    template = ":release-qemu-config-template",
)

genrule(
    name = "libcxx_binaries",
    srcs = [
        _RELEASE + "score-image-sdk-trixie-ebclfsa-ebcl-qemuarm64.tar.gz",
        _SOURCES + "linux-libcxx/files/linux-libcxx-test.cpp",
        _SOURCES + "linux-libcxx/files/linux-libcxx-shared-test.cpp",
        _SOURCES + "linux-libcxx/files/linux-libcxx-musl-shared-test.c",
        _SOURCES + "lisa-libcxx-test/files/main.cpp",
        _SOURCES + "lisa-libcxx-test/files/CMakeLists.txt",
    ],
    outs = [
        "sdk-tests/linux-libcxx-test",
        "sdk-tests/linux-libcxx-test-shared",
        "sdk-tests/linux-libcxx-musl-shared-test",
        "sdk-tests/lisa-libcxx-rtti-exceptions-test",
    ],
    cmd = "bash $(location build_tests.sh) " +
          "$(location " + _RELEASE + "score-image-sdk-trixie-ebclfsa-ebcl-qemuarm64.tar.gz) " +
          "$(RULEDIR)/sdk-tests " +
          "$(location " + _SOURCES + "linux-libcxx/files/linux-libcxx-test.cpp) " +
          "$(location " + _SOURCES + "linux-libcxx/files/linux-libcxx-shared-test.cpp) " +
          "$(location " + _SOURCES + "linux-libcxx/files/linux-libcxx-musl-shared-test.c) " +
          "$$(dirname $(location " + _SOURCES + "lisa-libcxx-test/files/main.cpp))",
    local = True,
    tags = ["manual"],
    tools = ["build_tests.sh"],
)

py_itf_test(
    name = "libcxx_qemu_test",
    timeout = "long",
    srcs = ["test_libcxx.py"],
    args = [
        "--qemu-config=$(location :qemu_config)",
        "--qemu-kernel=$(location :release-vmlinux)",
        "--qemu-rootfs=$(location :release.wic)",
    ],
    data = [
        ":libcxx_binaries",
        ":qemu_config",
        ":release.wic",
        ":release-vmlinux",
    ],
    plugins = ["@score_itf//score/itf/plugins:qemu_plugin"],
    tags = [
        "manual",
        "qemu-integration",
    ],
    target_compatible_with = ["@platforms//os:linux"],
    visibility = ["//score/tests:__pkg__"],
)
