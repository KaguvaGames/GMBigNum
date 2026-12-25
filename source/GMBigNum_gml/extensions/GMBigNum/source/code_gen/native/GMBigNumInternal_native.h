// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
}


namespace gm_structs
{

}

namespace gm::wire::codec
{
}

namespace gm::wire::details
{
}

std::string __bignum_native_version();
bool __bignum_native_ready();
std::string __bignum_native_last_error();
std::string __bignum_native_parse(std::string_view a);
std::string __bignum_native_add(std::string_view a, std::string_view b);
std::string __bignum_native_sub(std::string_view a, std::string_view b);
std::string __bignum_native_mul(std::string_view a, std::string_view b);
std::string __bignum_native_div(std::string_view a, std::string_view b);
std::string __bignum_native_mod(std::string_view a, std::string_view b);
std::string __bignum_native_pow(std::string_view a, double p);
std::string __bignum_native_sqrt(std::string_view a);
std::string __bignum_native_gcd(std::string_view a, std::string_view b);
std::string __bignum_native_factorial(double n);
double __bignum_native_cmp(std::string_view a, std::string_view b);
std::string __bignum_native_format(std::string_view a, std::string_view sep);
double __bignum_native_digits(std::string_view a);
