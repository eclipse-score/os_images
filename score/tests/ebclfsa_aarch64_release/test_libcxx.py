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

"""Run SDK-built probes using only the libraries shipped in the release image."""

import os
from pathlib import Path
import shlex

import pytest


@pytest.mark.parametrize(
    ("binary", "expected"),
    [
        ("linux-libcxx-test", b"exception handled in thread"),
        ("linux-libcxx-test-shared", b"shared libc++ runtime"),
        ("linux-libcxx-musl-shared-test", b"shared musl runtime"),
        (
            "lisa-libcxx-rtti-exceptions-test",
            b"lisa-libcxx RTTI and exceptions work",
        ),
    ],
)
def test_sdk_binary_on_release_image(target, binary, expected):
    local_path = (
        Path(os.environ["TEST_SRCDIR"])
        / os.environ["TEST_WORKSPACE"]
        / "score/tests/ebclfsa_aarch64_release/sdk-tests"
        / binary
    )
    assert local_path.is_file(), f"Missing SDK-built test executable: {local_path}"

    exit_code, output = target.execute(f"test ! -e /usr/bin/{binary} 2>&1")
    assert exit_code == 0, (
        f"Test executable unexpectedly shipped in release: {binary}: {output!r}"
    )

    exit_code, output = target.execute("mktemp -d /tmp/score-sdk-test.XXXXXXXX 2>&1")
    assert exit_code == 0, output
    remote_dir = shlex.quote(output.decode().strip())
    remote_path = f"{remote_dir}/{binary}"
    try:
        target.upload(str(local_path), remote_path)
        exit_code, output = target.execute(
            f"chmod 700 {remote_path} && {remote_path} 2>&1"
        )
        assert exit_code == 0, output
        assert output.strip() == expected
    finally:
        exit_code, output = target.execute(f"rm -rf -- {remote_dir} 2>&1")
        assert exit_code == 0, output
