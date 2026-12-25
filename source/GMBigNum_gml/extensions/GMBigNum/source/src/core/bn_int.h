// GMBigNum exact integers: the native core. Whole numbers of any size in base 10^9, read from and written to decimal text.
// Uses GMBigNum by Kaguva Games.
#pragma once

#include <cstdint>
#include <string>
#include <string_view>
#include <vector>

namespace gmbn
{

using Mag = std::vector<std::uint32_t>;  // magnitude, base 10^9, lowest group first, no high zero groups (0 is empty)

constexpr std::uint32_t kBase = 1000000000u;
constexpr int kBaseDigits = 9;
// The largest answer made, in decimal digits: past it a function fails instead of using all the memory.
constexpr std::size_t kMaxDigits = 20000000;

struct Int
{
    bool neg = false;
    Mag mag;
    bool zero() const { return mag.empty(); }
};

// Text: spaces around, a sign, digits, an optional fraction and exponent ("1.5e30"); the fraction is cut off (towards 0).
bool parse(std::string_view text, Int& out);
std::string to_string(const Int& v);
std::string format(const Int& v, std::string_view separator);  // digits in groups of three
std::size_t digits(const Int& v);

int compare(const Int& a, const Int& b);
Int add(const Int& a, const Int& b);
Int sub(const Int& a, const Int& b);
Int mul(const Int& a, const Int& b);
// Cut towards 0; the remainder has a's sign. False when b is 0.
bool divmod(const Int& a, const Int& b, Int& q, Int& r);
// False when the answer would be larger than kMaxDigits.
bool pow(const Int& a, std::uint64_t power, Int& out);
bool isqrt(const Int& a, Int& out);  // false for a < 0
Int gcd(Int a, Int b);
bool factorial(std::uint32_t n, Int& out);

// Magnitudes, for tests
int compare_mag(const Mag& a, const Mag& b);
Mag mul_mag(const Mag& a, const Mag& b);
Mag mul_schoolbook(const Mag& a, const Mag& b);

}  // namespace gmbn
