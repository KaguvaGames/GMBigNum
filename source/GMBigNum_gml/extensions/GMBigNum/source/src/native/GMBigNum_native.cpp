// GMBigNum extension: the GML functions (declarations generated from spec.gmidl in code_gen/native). The work is in
// src/core/bn_int.cpp.
#include "GMBigNum_native.h"

#include "bn_int.h"

#include <cmath>
#include <new>
#include <string>

using namespace gmbn;

#define GMBIGNUM_VERSION "1.0.0"

namespace
{

// Only the game's thread touches it
std::string gError;

std::string fail(const char* message)
{
    gError = message;
    return std::string();
}

// Runs f; memory that runs out becomes an error
template <typename F> std::string careful(F&& f)
{
#if defined(__cpp_exceptions) || defined(_CPPUNWIND)
    try
    {
        return f();
    }
    catch (const std::bad_alloc&)
    {
        return fail("not enough memory");
    }
    catch (...)
    {
        return fail("unexpected error");
    }
#else
    return f();
#endif
}

bool read(const std::string& text, Int& out)
{
    if (parse(text, out))
        return true;
    gError = "not a whole number: \"" + text.substr(0, 40) + (text.size() > 40 ? "...\"" : "\"");
    return false;
}

// A whole number of a GML real from 0 up to limit, or false
bool count(double v, double limit, std::uint64_t& out)
{
    if (!(v >= 0) || v > limit || std::floor(v) != v)
        return false;
    out = static_cast<std::uint64_t>(v);
    return true;
}

template <typename F> std::string two(const std::string& a, const std::string& b, F&& f)
{
    return careful([&]() -> std::string {
        Int x, y;
        if (!read(a, x) || !read(b, y))
            return std::string();
        gError.clear();
        return f(x, y);
    });
}

} // namespace

std::string __bignum_native_version() { return "GMBigNum " GMBIGNUM_VERSION; }
bool __bignum_native_ready() { return true; }
std::string __bignum_native_last_error() { return gError; }

std::string __bignum_native_parse(std::string_view a)
{
    return careful([&]() -> std::string {
        Int x;
        if (!read(std::string(a), x))
            return std::string();
        gError.clear();
        return to_string(x);
    });
}

std::string __bignum_native_add(std::string_view a, std::string_view b)
{
    return two(std::string(a), std::string(b), [](const Int& x, const Int& y) { return to_string(add(x, y)); });
}

std::string __bignum_native_sub(std::string_view a, std::string_view b)
{
    return two(std::string(a), std::string(b), [](const Int& x, const Int& y) { return to_string(sub(x, y)); });
}

std::string __bignum_native_mul(std::string_view a, std::string_view b)
{
    return two(std::string(a), std::string(b), [](const Int& x, const Int& y) {
        if (digits(x) + digits(y) > kMaxDigits + 1)
            return fail("the result would have too many digits");
        return to_string(mul(x, y));
    });
}

std::string __bignum_native_div(std::string_view a, std::string_view b)
{
    return two(std::string(a), std::string(b), [](const Int& x, const Int& y) {
        Int q, r;
        return divmod(x, y, q, r) ? to_string(q) : fail("division by zero");
    });
}

std::string __bignum_native_mod(std::string_view a, std::string_view b)
{
    return two(std::string(a), std::string(b), [](const Int& x, const Int& y) {
        Int q, r;
        return divmod(x, y, q, r) ? to_string(r) : fail("division by zero");
    });
}

std::string __bignum_native_pow(std::string_view a, double p)
{
    return careful([&]() -> std::string {
        Int x, r;
        std::uint64_t n;
        if (!read(std::string(a), x))
            return std::string();
        if (!count(p, 4294967295.0, n))
            return fail("the power must be a whole number from 0 up");
        if (!pow(x, n, r))
            return fail("the result would have too many digits");
        gError.clear();
        return to_string(r);
    });
}

std::string __bignum_native_sqrt(std::string_view a)
{
    return careful([&]() -> std::string {
        Int x, r;
        if (!read(std::string(a), x))
            return std::string();
        if (!isqrt(x, r))
            return fail("square root of a negative number");
        gError.clear();
        return to_string(r);
    });
}

std::string __bignum_native_gcd(std::string_view a, std::string_view b)
{
    return two(std::string(a), std::string(b), [](const Int& x, const Int& y) { return to_string(gcd(x, y)); });
}

std::string __bignum_native_factorial(double n)
{
    return careful([&]() -> std::string {
        std::uint64_t k;
        Int r;
        if (!count(n, 1000000.0, k) || !factorial(static_cast<std::uint32_t>(k), r))
            return fail("factorial needs a whole number from 0 to 1000000");
        gError.clear();
        return to_string(r);
    });
}

double __bignum_native_cmp(std::string_view a, std::string_view b)
{
    Int x, y;
    if (!read(std::string(a), x) || !read(std::string(b), y))
        return -2;
    gError.clear();
    return compare(x, y);
}

std::string __bignum_native_format(std::string_view a, std::string_view sep)
{
    return careful([&]() -> std::string {
        Int x;
        if (!read(std::string(a), x))
            return std::string();
        gError.clear();
        return format(x, std::string(sep));
    });
}

double __bignum_native_digits(std::string_view a)
{
    Int x;
    if (!read(std::string(a), x))
        return -1;
    gError.clear();
    return static_cast<double>(digits(x));
}
