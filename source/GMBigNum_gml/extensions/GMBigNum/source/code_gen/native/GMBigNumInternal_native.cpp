// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMBigNumInternal_native.h"
#include "GMBigNumInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

GMEXPORT char* __EXT_NATIVE____bignum_native_version()
{
    static std::string __result;
    __result = __bignum_native_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE____bignum_native_ready()
{
    auto&& __result = __bignum_native_ready();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE____bignum_native_last_error()
{
    static std::string __result;
    __result = __bignum_native_last_error();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE____bignum_native_parse(char* a)
{
    static std::string __result;
    __result = __bignum_native_parse(a);
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE____bignum_native_add(char* a, char* b)
{
    static std::string __result;
    __result = __bignum_native_add(a, b);
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE____bignum_native_sub(char* a, char* b)
{
    static std::string __result;
    __result = __bignum_native_sub(a, b);
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE____bignum_native_mul(char* a, char* b)
{
    static std::string __result;
    __result = __bignum_native_mul(a, b);
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE____bignum_native_div(char* a, char* b)
{
    static std::string __result;
    __result = __bignum_native_div(a, b);
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE____bignum_native_mod(char* a, char* b)
{
    static std::string __result;
    __result = __bignum_native_mod(a, b);
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE____bignum_native_pow(char* a, double p)
{
    static std::string __result;
    __result = __bignum_native_pow(a, static_cast<double>(p));
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE____bignum_native_sqrt(char* a)
{
    static std::string __result;
    __result = __bignum_native_sqrt(a);
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE____bignum_native_gcd(char* a, char* b)
{
    static std::string __result;
    __result = __bignum_native_gcd(a, b);
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE____bignum_native_factorial(double n)
{
    static std::string __result;
    __result = __bignum_native_factorial(static_cast<double>(n));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE____bignum_native_cmp(char* a, char* b)
{
    auto&& __result = __bignum_native_cmp(a, b);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE____bignum_native_format(char* a, char* sep)
{
    static std::string __result;
    __result = __bignum_native_format(a, sep);
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE____bignum_native_digits(char* a)
{
    auto&& __result = __bignum_native_digits(a);
    return static_cast<double>(__result);
}

