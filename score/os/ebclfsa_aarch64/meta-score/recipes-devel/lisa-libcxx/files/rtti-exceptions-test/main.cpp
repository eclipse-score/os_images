/********************************************************************************
 * Copyright (c) 2026 Contributors to the Eclipse Foundation
 *
 * See the NOTICE file(s) distributed with this work for additional
 * information regarding copyright ownership.
 *
 * This program and the accompanying materials are made available under the
 * terms of the Apache License Version 2.0 which is available at
 * https://www.apache.org/licenses/LICENSE-2.0
 *
 * SPDX-License-Identifier: Apache-2.0
 ********************************************************************************/

#include <cstring>
#include <exception>
#include <stdexcept>
#include <typeinfo>
#include <unistd.h>

namespace {

class Base {
public:
    virtual ~Base() = default;
};

class Derived final : public Base {};

constexpr char success[] = "lisa-libcxx RTTI and exceptions work\n";

}  // namespace

int main() {
    Derived derived;
    Base& base = derived;
    if (dynamic_cast<Derived*>(&base) != &derived ||
        typeid(base) != typeid(Derived)) {
        return 1;
    }

    try {
        throw std::runtime_error("exception handled");
    } catch (const std::runtime_error& error) {
        if (std::strcmp(error.what(), "exception handled") != 0) {
            return 2;
        }
    } catch (...) {
        return 3;
    }

    return ::write(STDOUT_FILENO, success, sizeof(success) - 1) ==
                   static_cast<ssize_t>(sizeof(success) - 1)
               ? 0
               : 4;
}
