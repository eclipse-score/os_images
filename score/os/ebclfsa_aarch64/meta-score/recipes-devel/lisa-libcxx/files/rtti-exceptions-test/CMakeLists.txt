# Copyright (c) 2026 Contributors to the Eclipse Foundation
# SPDX-License-Identifier: Apache-2.0

cmake_minimum_required(VERSION 3.20)
project(lisa_libcxx_rtti_exceptions_test LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

add_executable(lisa-libcxx-rtti-exceptions-test main.cpp)
