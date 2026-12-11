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


def test_linux_libcxx_threads_rtti_and_exceptions(target):
    exit_code, output = target.execute("test ! -e /opt/linux-libcxx")
    assert exit_code == 0, output

    exit_code, output = target.execute("/usr/bin/linux-libcxx-test")
    assert exit_code == 0, output
    assert output.strip() == b"exception handled in thread"
