// GMBigNum: very large numbers for idle and clicker games, in pure GML. Uses GMBigNum by Kaguva Games.
//
// A number is an array [mantissa, exponent]: value = mantissa * 10^exponent, with 1 <= |mantissa| < 10 (or both 0) and a
// whole exponent up to about 9e15 either way, so numbers reach about 1e9000000000000000. The design follows
// break_infinity.js by Patashu (MIT); this is a new implementation in GML, no code was copied.
//
// Every function takes plain numbers, numeric strings and bignums alike. Functions that make a bignum take an optional
// last argument `out`: an existing bignum to write the answer into (no new array, no garbage). `out` may be one of the
// inputs: bignum_add(gold, income, gold) adds in place.
//
// GameMaker compares numbers with an epsilon (0.00001 by default, math_set_epsilon), in ==, <, > and the others, on every
// platform. GMBigNum never compares two mantissas directly: it scales their difference first, so 1.000001 and 1.000002
// stay different whatever the epsilon is.

#macro BIGNUM_VERSION "1.0.0"
/// The largest exponent: beyond it numbers stay at about 9.99e9000000000000000 (and the same negative).
#macro BIGNUM_EXP_LIMIT 9000000000000000.0
/// Digits a mantissa holds: adding numbers further apart than this changes nothing.
#macro BIGNUM_MAX_DIGITS 17
/// Mantissa differences are multiplied by this before they are compared, so GameMaker's epsilon never hides them.
#macro __BIGNUM_SCALE 1000000000000000.0

// Styles for bignum_format_as.
#macro BIGNUM_STYLE_SHORT 0
#macro BIGNUM_STYLE_SCIENTIFIC 1
#macro BIGNUM_STYLE_ENGINEERING 2
#macro BIGNUM_STYLE_WORDS 3
#macro BIGNUM_STYLE_PLAIN 4

global.__bignum_p10 = __bignum_make_powers();
global.__bignum_names = __bignum_make_names();

// ---- making numbers ---------------------------------------------------------------------------------------------------

/// @func bignum([value], [out])
/// @desc A bignum from a number, a numeric string ("1.5e300", "-42", "0.25") or another bignum (copied). No value: 0.
/// @desc A string that isn't a number gives 0 (bignum_from_string tells you instead). NaN gives 0; infinity gives the largest bignum.
/// @returns {array} the bignum
function bignum(value = 0, out = undefined) {
    if (is_undefined(out)) out = [0, 0];
    if (is_array(value)) {
        out[@ 0] = value[0];
        out[@ 1] = value[1];
        return out;
    }
    if (is_string(value)) {
        var r = __bignum_parse(value);
        if (is_undefined(r)) {
            out[@ 0] = 0;
            out[@ 1] = 0;
            return out;
        }
        out[@ 0] = r[0];
        out[@ 1] = r[1];
        return out;
    }
    if (is_undefined(value)) {
        out[@ 0] = 0;
        out[@ 1] = 0;
        return out;
    }
    if (!is_numeric(value)) throw "GMBigNum: bignum() needs a number, a string or a bignum, not " + typeof(value);
    return __bignum_set(out, real(value), 0);
}

/// @func bignum_make(mantissa, exponent, [out])
/// @desc The bignum mantissa * 10^exponent. Any mantissa: it is normalised (bignum_make(250, 3) is 2.5e5). The exponent is rounded down to a whole number.
/// @returns {array} the bignum
function bignum_make(mantissa, exponent, out = undefined) {
    if (is_undefined(out)) out = [0, 0];
    return __bignum_set(out, real(mantissa), floor(real(exponent)));
}

/// @func bignum_from_string(text, [fallback])
/// @desc Reads a number written as "123", "-4.5", "1.5e300", "2E-7", "inf" or "-inf" (spaces around it are ignored). Reads what bignum_to_string writes.
/// @returns {array} the bignum, or `fallback` (undefined) when the text isn't a number
function bignum_from_string(text, fallback = undefined) {
    var r = __bignum_parse(text);
    return is_undefined(r) ? fallback : r;
}

/// @func bignum_to_string(num)
/// @desc Writes a bignum as text for saving, such as "1.2345678901234567e300", that reads back to exactly the same bignum with bignum_from_string, on every platform. It uses as few digits as it can.
/// @returns {string}
function bignum_to_string(num) {
    if (!is_array(num)) num = bignum(num);
    var m = num[0], e = num[1];
    if (m == 0) return "0";
    var a = abs(m), t = "", p, n;
    // the shortest of 15, 16 or 17 digits that reads back to the very same number
    for (p = 14; p <= 16; p++) {
        t = string_format(a, 1, p);
        if (p == 16 || (real(t) - a) * __BIGNUM_SCALE == 0) break;
    }
    n = string_length(t);
    while (n > 1 && string_char_at(t, n) == "0") n--;
    if (string_char_at(t, n) == ".") n--;
    t = string_copy(t, 1, n);
    if (m < 0) t = "-" + t;
    if (e == 0) return t;
    return t + "e" + __bignum_whole_text(e);
}

/// @func bignum_copy(num, [out])
/// @desc A copy of a bignum.
/// @returns {array} the copy
function bignum_copy(num, out = undefined) {
    return bignum(num, out);
}

/// @func bignum_is(value)
/// @desc Whether a value looks like a bignum (an array of two numbers).
/// @returns {bool}
function bignum_is(value) {
    return is_array(value) && array_length(value) == 2 && is_real(value[0]) && is_real(value[1]);
}

/// @func bignum_mantissa(num)
/// @desc The mantissa: from 1 to just under 10 (or -10 to -1), or 0.
/// @returns {real}
function bignum_mantissa(num) {
    if (!is_array(num)) num = bignum(num);
    return num[0];
}

/// @func bignum_exponent(num)
/// @desc The exponent: the power of ten, a whole number.
/// @returns {real}
function bignum_exponent(num) {
    if (!is_array(num)) num = bignum(num);
    return num[1];
}

/// @func bignum_to_real(num)
/// @desc The bignum as a GameMaker number. Above about 1.8e308 it is infinity; below about 5e-324 it is 0.
/// @returns {real}
function bignum_to_real(num) {
    if (!is_array(num)) return is_string(num) ? bignum_to_real(bignum(num)) : real(num);
    var e = num[1];
    if (e > 308) return num[0] * infinity;
    if (e < -330) return 0;
    if (e < -300) return num[0] * global.__bignum_p10[e + 300 + 400] * global.__bignum_p10[100];
    return num[0] * global.__bignum_p10[e + 400];
}

// ---- arithmetic -------------------------------------------------------------------------------------------------------

/// @func bignum_add(a, b, [out])
/// @desc a + b. Like break_infinity, the sum is rounded to 15 significant digits, so adding whole numbers stays exact (1 added 100000 times is 100000).
/// @returns {array} the sum
function bignum_add(a, b, out = undefined) {
    if (!is_array(a)) a = bignum(a);
    if (!is_array(b)) b = bignum(b);
    if (is_undefined(out)) out = [0, 0];
    return __bignum_add(out, a[0], a[1], b[0], b[1]);
}

/// @func bignum_sub(a, b, [out])
/// @desc a - b (rounded to 15 significant digits, as bignum_add).
/// @returns {array} the difference
function bignum_sub(a, b, out = undefined) {
    if (!is_array(a)) a = bignum(a);
    if (!is_array(b)) b = bignum(b);
    if (is_undefined(out)) out = [0, 0];
    return __bignum_add(out, a[0], a[1], -b[0], b[1]);
}

/// @func bignum_mul(a, b, [out])
/// @desc a * b. A plain number for b is used as it is, with no bignum made for it.
/// @returns {array} the product
function bignum_mul(a, b, out = undefined) {
    if (!is_array(a)) a = bignum(a);
    if (is_undefined(out)) out = [0, 0];
    var m, e = a[1];
    if (is_array(b)) {
        m = a[0] * b[0];
        e += b[1];
    } else if (is_real(b)) {
        m = a[0] * b;
    } else {
        b = bignum(b);
        m = a[0] * b[0];
        e += b[1];
    }
    var am = abs(m);
    if ((am - 1) * __BIGNUM_SCALE >= 0) {
        if ((am - 10) * __BIGNUM_SCALE < 0) {
            if (e > BIGNUM_EXP_LIMIT || e < -BIGNUM_EXP_LIMIT) return __bignum_set(out, m, e);
            out[@ 0] = m;
            out[@ 1] = e;
            return out;
        }
        if ((am - 100) * __BIGNUM_SCALE < 0) {
            m /= 10;
            e += 1;
            if (e > BIGNUM_EXP_LIMIT) return __bignum_set(out, m, e);
            out[@ 0] = m;
            out[@ 1] = e;
            return out;
        }
    }
    return __bignum_set(out, m, e);
}

/// @func bignum_div(a, b, [out])
/// @desc a / b. Dividing by 0 gives 0 for 0 / 0 and the largest bignum (with a's sign) otherwise.
/// @returns {array} the quotient
function bignum_div(a, b, out = undefined) {
    if (!is_array(a)) a = bignum(a);
    if (!is_array(b)) b = bignum(b);
    if (is_undefined(out)) out = [0, 0];
    var am = a[0], bm = b[0];
    if (bm == 0) return __bignum_saturate(out, am, am == 0);
    if (am == 0) {
        out[@ 0] = 0;
        out[@ 1] = 0;
        return out;
    }
    var m = am / bm, e = a[1] - b[1];
    if ((abs(m) - 1) * __BIGNUM_SCALE < 0) {
        m *= 10;
        e -= 1;
    }
    if (e > BIGNUM_EXP_LIMIT || e < -BIGNUM_EXP_LIMIT) return __bignum_set(out, m, e);
    out[@ 0] = m;
    out[@ 1] = e;
    return out;
}

/// @func bignum_neg(num, [out])
/// @desc -num.
/// @returns {array}
function bignum_neg(num, out = undefined) {
    if (!is_array(num)) num = bignum(num);
    if (is_undefined(out)) out = [0, 0];
    out[@ 0] = -num[0];
    out[@ 1] = num[1];
    return out;
}

/// @func bignum_abs(num, [out])
/// @desc |num|.
/// @returns {array}
function bignum_abs(num, out = undefined) {
    if (!is_array(num)) num = bignum(num);
    if (is_undefined(out)) out = [0, 0];
    out[@ 0] = abs(num[0]);
    out[@ 1] = num[1];
    return out;
}

/// @func bignum_recip(num, [out])
/// @desc 1 / num.
/// @returns {array}
function bignum_recip(num, out = undefined) {
    return bignum_div([1, 0], num, out);
}

/// @func bignum_sqr(num, [out])
/// @desc num * num.
/// @returns {array}
function bignum_sqr(num, out = undefined) {
    return bignum_mul(num, num, out);
}

// ---- powers, roots and logarithms -------------------------------------------------------------------------------------

/// @func bignum_pow(num, power, [out])
/// @desc num to a power (a number, or a bignum that fits in one). Whole powers up to 1024 are worked out by multiplying, so they keep their digits (2^10 is exactly 1024); other powers go through logarithms. A negative num needs a whole power (else 0).
/// @returns {array}
function bignum_pow(num, p, out = undefined) {
    if (!is_array(num)) num = bignum(num);
    if (is_array(p)) p = bignum_to_real(p);
    p = real(p);
    if (is_undefined(out)) out = [0, 0];
    var m = num[0], e = num[1], P = global.__bignum_p10;
    var whole = (p - floor(p)) * __BIGNUM_SCALE == 0;
    if (m == 0) {
        if (p * P[700] * P[700] == 0) return __bignum_set(out, 1, 0);
        if (p > 0) return __bignum_set(out, 0, 0);
        return __bignum_saturate(out, 1, false);
    }
    var neg = false;
    if (m < 0) {
        if (!whole) return __bignum_set(out, 0, 0);
        neg = (p - 2 * floor(p / 2)) != 0;
        m = -m;
    }
    if (whole && abs(p) <= 1024) {
        // square and multiply on plain numbers, moving powers of 1e150 into the exponent only when needed: few roundings
        var rm = 1, re = 0, bm = m, be = e, k = abs(p), big = P[550];
        while (k > 0) {
            if ((k - 2 * floor(k / 2)) != 0) {
                rm *= bm;
                re += be;
                if (rm > big) {
                    rm /= big;
                    re += 150;
                }
            }
            k = floor(k / 2);
            if (k > 0) {
                bm *= bm;
                be += be;
                if (bm > big) {
                    bm /= big;
                    be += 150;
                }
            }
        }
        if (re > 2 * BIGNUM_EXP_LIMIT) return (p > 0) ? __bignum_saturate(out, neg ? -1 : 1, false) : __bignum_set(out, 0, 0);
        if (p > 0) return __bignum_set(out, neg ? -rm : rm, re);
        __bignum_set(out, neg ? -rm : rm, re);
        return bignum_div([1, 0], out, out);
    }
    // through logarithms, keeping the whole part of e * p apart so big exponents lose as little as they can
    var pe = e * p, ipe = floor(pe);
    var f = (pe - ipe) + p * log10(m);
    var fi = floor(f);
    return __bignum_set(out, (neg ? -1 : 1) * power(10, f - fi), ipe + fi);
}

/// @func bignum_pow10(power, [out])
/// @desc 10 to a power (a number). bignum_pow10(1e12) is 1e1000000000000.
/// @returns {array}
function bignum_pow10(p, out = undefined) {
    if (is_array(p)) p = bignum_to_real(p);
    if (is_undefined(out)) out = [0, 0];
    var e = floor(p);
    return __bignum_set(out, power(10, p - e), e);
}

/// @func bignum_exp(num, [out])
/// @desc e (2.718...) to the power num.
/// @returns {array}
function bignum_exp(num, out = undefined) {
    if (is_array(num)) num = bignum_to_real(num);
    return bignum_pow10(real(num) * 0.43429448190325182, out);
}

/// @func bignum_sqrt(num, [out])
/// @desc The square root. Negative num gives 0.
/// @returns {array}
function bignum_sqrt(num, out = undefined) {
    if (!is_array(num)) num = bignum(num);
    if (is_undefined(out)) out = [0, 0];
    var m = num[0], e = num[1];
    if (m <= 0) return __bignum_set(out, 0, 0);
    if ((e - 2 * floor(e / 2)) != 0) {
        m *= 10;
        e -= 1;
    }
    return __bignum_set(out, sqrt(m), e / 2);
}

/// @func bignum_cbrt(num, [out])
/// @desc The cube root (negative num gives a negative root).
/// @returns {array}
function bignum_cbrt(num, out = undefined) {
    if (!is_array(num)) num = bignum(num);
    if (is_undefined(out)) out = [0, 0];
    var m = num[0], e = num[1];
    if (m == 0) return __bignum_set(out, 0, 0);
    var r = e - 3 * floor(e / 3);
    m *= global.__bignum_p10[r + 400];
    e -= r;
    var c = power(abs(m), 1 / 3);
    return __bignum_set(out, (m < 0) ? -c : c, e / 3);
}

/// @func bignum_root(num, n, [out])
/// @desc The n-th root: num to the power 1 / n.
/// @returns {array}
function bignum_root(num, n, out = undefined) {
    return bignum_pow(num, 1 / real(n), out);
}

/// @func bignum_log10(num)
/// @desc The base-10 logarithm, as a number: about the exponent, with the mantissa's part after the point. 0 gives -infinity; negative num gives NaN.
/// @returns {real}
function bignum_log10(num) {
    if (!is_array(num)) num = bignum(num);
    var m = num[0];
    if (m == 0) return -infinity;
    if (m < 0) return NaN;
    return num[1] + log10(m);
}

/// @func bignum_ln(num)
/// @desc The natural logarithm, as a number.
/// @returns {real}
function bignum_ln(num) {
    return bignum_log10(num) * 2.3025850929940457;
}

/// @func bignum_log2(num)
/// @desc The base-2 logarithm, as a number.
/// @returns {real}
function bignum_log2(num) {
    return bignum_log10(num) * 3.3219280948873622;
}

/// @func bignum_log(num, base)
/// @desc The logarithm to any base (a number or a bignum), as a number.
/// @returns {real}
function bignum_log(num, base) {
    return bignum_log10(num) / bignum_log10(base);
}

// ---- rounding ---------------------------------------------------------------------------------------------------------

/// @func bignum_floor(num, [out])
/// @desc Rounds down to a whole number. Numbers of 17 digits or more are whole already.
/// @returns {array}
function bignum_floor(num, out = undefined) {
    return __bignum_round(num, out, 0);
}

/// @func bignum_ceil(num, [out])
/// @desc Rounds up to a whole number.
/// @returns {array}
function bignum_ceil(num, out = undefined) {
    return __bignum_round(num, out, 1);
}

/// @func bignum_round(num, [out])
/// @desc Rounds to the nearest whole number; halves go up (2.5 to 3, -2.5 to -2), the same on every platform.
/// @returns {array}
function bignum_round(num, out = undefined) {
    return __bignum_round(num, out, 2);
}

/// @func bignum_trunc(num, [out])
/// @desc Drops the part after the point (towards 0).
/// @returns {array}
function bignum_trunc(num, out = undefined) {
    return __bignum_round(num, out, 3);
}

// ---- comparing --------------------------------------------------------------------------------------------------------

/// @func bignum_cmp(a, b)
/// @desc -1 when a < b, 0 when they are equal, 1 when a > b. Exact: no epsilon.
/// @returns {real}
function bignum_cmp(a, b) {
    if (!is_array(a)) a = bignum(a);
    if (!is_array(b)) b = bignum(b);
    var am = a[0], bm = b[0], d;
    // a mantissa is 0 or at least 1 away from 0, so these plain comparisons are safe from the epsilon
    if (am > 0) {
        if (bm <= 0) return 1;
        if (a[1] != b[1]) return (a[1] > b[1]) ? 1 : -1;
    } else if (am < 0) {
        if (bm >= 0) return -1;
        if (a[1] != b[1]) return (a[1] > b[1]) ? -1 : 1;
    } else {
        return (bm > 0) ? -1 : ((bm < 0) ? 1 : 0);
    }
    d = (am - bm) * __BIGNUM_SCALE;
    return (d > 0) ? 1 : ((d < 0) ? -1 : 0);
}

/// @func bignum_eq(a, b)
/// @desc a == b, exactly.
/// @returns {bool}
function bignum_eq(a, b) {
    return bignum_cmp(a, b) == 0;
}

/// @func bignum_neq(a, b)
/// @desc a != b.
/// @returns {bool}
function bignum_neq(a, b) {
    return bignum_cmp(a, b) != 0;
}

/// @func bignum_lt(a, b)
/// @desc a < b.
/// @returns {bool}
function bignum_lt(a, b) {
    return bignum_cmp(a, b) < 0;
}

/// @func bignum_lte(a, b)
/// @desc a <= b.
/// @returns {bool}
function bignum_lte(a, b) {
    return bignum_cmp(a, b) <= 0;
}

/// @func bignum_gt(a, b)
/// @desc a > b.
/// @returns {bool}
function bignum_gt(a, b) {
    return bignum_cmp(a, b) > 0;
}

/// @func bignum_gte(a, b)
/// @desc a >= b. For "can I afford it": bignum_gte(gold, price).
/// @returns {bool}
function bignum_gte(a, b) {
    return bignum_cmp(a, b) >= 0;
}

/// @func bignum_eq_tolerance(a, b, [tolerance])
/// @desc Whether a and b differ by at most `tolerance` (1e-9) times the larger of them.
/// @returns {bool}
function bignum_eq_tolerance(a, b, tolerance = 0.000000001) {
    if (!is_array(a)) a = bignum(a);
    if (!is_array(b)) b = bignum(b);
    var d = bignum_abs(bignum_sub(a, b));
    if (d[0] == 0) return true;
    var big = (bignum_cmp(bignum_abs(a), bignum_abs(b)) >= 0) ? bignum_abs(a) : bignum_abs(b);
    return bignum_lte(d, bignum_mul(big, tolerance));
}

/// @func bignum_sign(num)
/// @desc -1, 0 or 1.
/// @returns {real}
function bignum_sign(num) {
    if (!is_array(num)) num = bignum(num);
    return (num[0] > 0) ? 1 : ((num[0] < 0) ? -1 : 0);
}

/// @func bignum_is_zero(num)
/// @desc Whether num is 0.
/// @returns {bool}
function bignum_is_zero(num) {
    if (!is_array(num)) num = bignum(num);
    return num[0] == 0;
}

/// @func bignum_max(a, b, [out])
/// @desc The larger of a and b (a copy).
/// @returns {array}
function bignum_max(a, b, out = undefined) {
    if (!is_array(a)) a = bignum(a);
    if (!is_array(b)) b = bignum(b);
    return bignum((bignum_cmp(a, b) >= 0) ? a : b, out);
}

/// @func bignum_min(a, b, [out])
/// @desc The smaller of a and b (a copy).
/// @returns {array}
function bignum_min(a, b, out = undefined) {
    if (!is_array(a)) a = bignum(a);
    if (!is_array(b)) b = bignum(b);
    return bignum((bignum_cmp(a, b) <= 0) ? a : b, out);
}

/// @func bignum_clamp(num, low, high, [out])
/// @desc num kept between low and high (a copy).
/// @returns {array}
function bignum_clamp(num, low, high, out = undefined) {
    if (!is_array(num)) num = bignum(num);
    if (bignum_cmp(num, low) < 0) return bignum(low, out);
    if (bignum_cmp(num, high) > 0) return bignum(high, out);
    return bignum(num, out);
}

// ---- idle-game prices -------------------------------------------------------------------------------------------------

/// @func bignum_afford_geometric(money, price_start, ratio, owned)
/// @desc How many items you can buy when the first costs price_start and each costs `ratio` times the one before (ratio > 1), when you own `owned` already. A whole number.
/// @returns {real}
function bignum_afford_geometric(money, price_start, ratio, owned) {
    if (!is_array(money)) money = bignum(money);
    var start = bignum_mul(price_start, bignum_pow(ratio, owned));
    if (bignum_cmp(money, start) < 0) return 0;
    var q = bignum_add(bignum_mul(bignum_div(money, start), ratio - 1), 1);
    var n = floor(bignum_log10(q) / log10(ratio));
    if (n < 1000000000000000.0) {
        // logarithms round: make sure n is the largest count that is affordable
        if (bignum_cmp(bignum_sum_geometric(n, price_start, ratio, owned), money) > 0) n -= 1;
        else if (bignum_cmp(bignum_sum_geometric(n + 1, price_start, ratio, owned), money) <= 0) n += 1;
    }
    return max(n, 0);
}

/// @func bignum_sum_geometric(count, price_start, ratio, owned)
/// @desc What `count` items cost together when the first costs price_start and each costs `ratio` times the one before, when you own `owned` already.
/// @returns {array}
function bignum_sum_geometric(count, price_start, ratio, owned) {
    if (count <= 0) return [0, 0];
    var start = bignum_mul(price_start, bignum_pow(ratio, owned));
    // start * (ratio^count - 1) / (ratio - 1)
    return bignum_div(bignum_mul(start, bignum_sub(bignum_pow(ratio, count), 1)), ratio - 1);
}

/// @func bignum_afford_arithmetic(money, price_start, price_add, owned)
/// @desc How many items you can buy when the first costs price_start and each costs price_add more than the one before, when you own `owned` already. A whole number.
/// @returns {real}
function bignum_afford_arithmetic(money, price_start, price_add, owned) {
    if (!is_array(money)) money = bignum(money);
    if (!is_array(price_add)) price_add = bignum(price_add);
    var start = bignum_add(price_start, bignum_mul(price_add, owned));
    if (bignum_cmp(money, start) < 0) return 0;
    // n = floor((-b + sqrt(b^2 + 2 * add * money)) / add), b = start - add / 2
    var b = bignum_sub(start, bignum_mul(price_add, 0.5));
    var root = bignum_sqrt(bignum_add(bignum_sqr(b), bignum_mul(bignum_mul(price_add, money), 2)));
    var n = floor(bignum_to_real(bignum_div(bignum_sub(root, b), price_add)));
    if (n < 1000000000000000.0) {
        if (bignum_cmp(bignum_sum_arithmetic(n, price_start, price_add, owned), money) > 0) n -= 1;
        else if (bignum_cmp(bignum_sum_arithmetic(n + 1, price_start, price_add, owned), money) <= 0) n += 1;
    }
    return max(n, 0);
}

/// @func bignum_sum_arithmetic(count, price_start, price_add, owned)
/// @desc What `count` items cost together when the first costs price_start and each costs price_add more than the one before, when you own `owned` already.
/// @returns {array}
function bignum_sum_arithmetic(count, price_start, price_add, owned) {
    if (count <= 0) return [0, 0];
    var start = bignum_add(price_start, bignum_mul(price_add, owned));
    // count * start + add * count * (count - 1) / 2
    return bignum_add(bignum_mul(start, count), bignum_mul(price_add, count * (count - 1) / 2));
}

// ---- text -------------------------------------------------------------------------------------------------------------

/// @func bignum_format(num, [decimals])
/// @desc Short idle-game text: 999, 1.23K, 45.60M, 7.89B, 1.00T, then two letters (1.00aa = 1e15, 1.00ab = 1e18 ... zz = 1e2040), then scientific. Below 1000 the number is shown with up to `decimals` (2) decimals and no trailing zeros.
/// @returns {string}
function bignum_format(num, decimals = 2) {
    return __bignum_format(num, decimals, BIGNUM_STYLE_SHORT);
}

/// @func bignum_format_sci(num, [decimals])
/// @desc Scientific notation, 1.23e45 (numbers below 1000 as plain numbers).
/// @returns {string}
function bignum_format_sci(num, decimals = 2) {
    return __bignum_format(num, decimals, BIGNUM_STYLE_SCIENTIFIC);
}

/// @func bignum_format_eng(num, [decimals])
/// @desc Engineering notation: the exponent is a multiple of 3, 12.30e45 (numbers below 1000 as plain numbers).
/// @returns {string}
function bignum_format_eng(num, decimals = 2) {
    return __bignum_format(num, decimals, BIGNUM_STYLE_ENGINEERING);
}

/// @func bignum_format_words(num, [decimals])
/// @desc In words: 1.23 thousand, 4.56 million ... 7.89 centillion (1e303); beyond that scientific.
/// @returns {string}
function bignum_format_words(num, decimals = 2) {
    return __bignum_format(num, decimals, BIGNUM_STYLE_WORDS);
}

/// @func bignum_format_plain(num, [separator])
/// @desc Every digit of a whole number with a separator (","): 1,234,567. Rounded to a whole number. From 1e15 on it gives bignum_format's text.
/// @returns {string}
function bignum_format_plain(num, separator = ",") {
    if (!is_array(num)) num = bignum(num);
    if (num[1] >= 15) return bignum_format(num);
    var v = floor(abs(bignum_to_real(num)) + 0.5);
    var t = __bignum_whole_text(v), s = "", n = string_length(t), i;
    for (i = 1; i <= n; i++) {
        s += string_char_at(t, i);
        if (i < n && ((n - i) mod 3) == 0) s += separator;
    }
    return (num[0] < 0 && v != 0) ? "-" + s : s;
}

/// @func bignum_format_as(num, style, [decimals])
/// @desc Text in a style chosen at run time (a player setting): BIGNUM_STYLE_SHORT, BIGNUM_STYLE_SCIENTIFIC, BIGNUM_STYLE_ENGINEERING, BIGNUM_STYLE_WORDS or BIGNUM_STYLE_PLAIN.
/// @returns {string}
function bignum_format_as(num, style, decimals = 2) {
    if (style == BIGNUM_STYLE_PLAIN) return bignum_format_plain(num);
    return __bignum_format(num, decimals, style);
}

/// @func bignum_suffix(group)
/// @desc The short suffix of 1000^group: 1 "K", 2 "M", 3 "B", 4 "T", 5 "aa", 6 "ab" ... 680 "zz"; "" for 0 and beyond.
/// @returns {string}
function bignum_suffix(group) {
    if (group <= 0) return "";
    if (group <= 4) return string_char_at("KMBT", group);
    var i = group - 5;
    if (i >= 676) return "";
    var a = floor(i / 26);
    return chr(97 + a) + chr(97 + i - 26 * a);
}

/// @func bignum_word(group)
/// @desc The English word for 1000^group: 1 "thousand", 2 "million" ... 101 "centillion"; "" for 0 and beyond.
/// @returns {string}
function bignum_word(group) {
    if (group <= 0 || group > 101) return "";
    return global.__bignum_names[group];
}

// ---- inside -----------------------------------------------------------------------------------------------------------

/// Powers of ten from 1e-400 to 1e400 at [k + 400], made with multiplications and divisions only: these give the same
/// bits on every platform (power() and log10() may differ in the last bit between C and JavaScript).
function __bignum_make_powers() {
    var t = array_create(801, 0), k;
    t[400] = 1;
    for (k = 1; k <= 22; k++) t[400 + k] = t[399 + k] * 10;  // exact
    for (k = 23; k <= 308; k++) {
        var h = floor(k / 2);
        t[400 + k] = t[400 + h] * t[400 + k - h];
    }
    for (k = 309; k <= 400; k++) t[400 + k] = infinity;
    for (k = 1; k <= 308; k++) t[400 - k] = 1 / t[400 + k];
    for (k = 309; k <= 400; k++) t[400 - k] = t[400 - 300] / t[400 + k - 300];
    return t;
}

function __bignum_make_names() {
    var small = ["", "thousand", "million", "billion", "trillion", "quadrillion", "quintillion", "sextillion", "septillion", "octillion", "nonillion"];
    var units = ["", "un", "duo", "tre", "quattuor", "quin", "sex", "septen", "octo", "novem"];
    var tens = ["", "dec", "vigint", "trigint", "quadragint", "quinquagint", "sexagint", "septuagint", "octogint", "nonagint"];
    var t = array_create(102, ""), g;
    for (g = 1; g <= 10; g++) t[g] = small[g];
    for (g = 11; g <= 100; g++) {
        var n = g - 1, tn = floor(n / 10);
        t[g] = units[n - 10 * tn] + tens[tn] + "illion";
    }
    t[101] = "centillion";
    return t;
}

/// Writes mantissa m and exponent e into out, normalised. m can be any number (0, tiny, huge, infinity, NaN).
function __bignum_set(out, m, e) {
    var a = abs(m);
    if ((a - 1) * __BIGNUM_SCALE >= 0 && (a - 10) * __BIGNUM_SCALE < 0) {
        // already normal (NaN never gets here: every comparison with it is false)
    } else if ((a - 10) * __BIGNUM_SCALE >= 0 && (a - 100) * __BIGNUM_SCALE < 0) {
        m /= 10;  // the usual case after a product
        e += 1;
    } else {
        var P = global.__bignum_p10;
        if (is_nan(m) || a * P[700] * P[700] == 0) {  // exact zero test: plain == 0 would also take 1e-6
            out[@ 0] = 0;
            out[@ 1] = 0;
            return out;
        }
        if (is_infinity(m)) return __bignum_saturate(out, m, false);
        var neg = m * P[700] * P[700] < 0;
        if ((a * P[700] - 1) < 0) {  // so small that 10^k would leave the table
            a *= P[700];
            e -= 300;
        }
        var k = floor(log10(a));
        var xs = a / P[k + 400];
        // log10 may be a bit off on some platforms: settle k by the division alone, so every platform ends the same
        if ((xs - 10) * __BIGNUM_SCALE >= 0) {
            k += 1;
            xs = a / P[k + 400];
        } else if ((xs - 1) * __BIGNUM_SCALE < 0) {
            k -= 1;
            xs = a / P[k + 400];
        }
        m = neg ? -xs : xs;
        e += k;
    }
    if (e > BIGNUM_EXP_LIMIT) return __bignum_saturate(out, m, false);
    if (e < -BIGNUM_EXP_LIMIT) {
        out[@ 0] = 0;
        out[@ 1] = 0;
        return out;
    }
    out[@ 0] = m;
    out[@ 1] = e;
    return out;
}

function __bignum_saturate(out, sign_of, zero) {
    if (zero) {
        out[@ 0] = 0;
        out[@ 1] = 0;
        return out;
    }
    out[@ 0] = (sign_of < 0) ? -9.999999999999998 : 9.999999999999998;
    out[@ 1] = BIGNUM_EXP_LIMIT;
    return out;
}

/// The sum of two mantissa-exponent pairs, as break_infinity: both mantissas scaled to 15-digit whole numbers, added and
/// rounded, so that sums of whole numbers stay exact.
function __bignum_add(out, am, ae, bm, be) {
    if (bm == 0) {
        out[@ 0] = am;
        out[@ 1] = ae;
        return out;
    }
    if (am == 0) {
        out[@ 0] = bm;
        out[@ 1] = be;
        return out;
    }
    var d = ae - be, M;
    if (d >= 0) {
        if (d > BIGNUM_MAX_DIGITS) {
            out[@ 0] = am;
            out[@ 1] = ae;
            return out;
        }
        M = floor(am * 100000000000000.0 + bm * global.__bignum_p10[414 - d] + 0.5);
    } else {
        if (d < -BIGNUM_MAX_DIGITS) {
            out[@ 0] = bm;
            out[@ 1] = be;
            return out;
        }
        M = floor(bm * 100000000000000.0 + am * global.__bignum_p10[414 + d] + 0.5);
        ae = be;
    }
    // M is a whole number below 2e15: comparing it is safe from the epsilon
    var aM = abs(M);
    if (aM >= 100000000000000.0) {
        if (aM >= 1000000000000000.0) {
            if (ae >= BIGNUM_EXP_LIMIT) return __bignum_saturate(out, M, false);
            out[@ 0] = M / 1000000000000000.0;
            out[@ 1] = ae + 1;
            return out;
        }
        out[@ 0] = M / 100000000000000.0;
        out[@ 1] = ae;
        return out;
    }
    return __bignum_set(out, M, ae - 14);
}

/// how: 0 floor, 1 ceil, 2 round half up, 3 towards 0
function __bignum_round(num, out, how) {
    if (!is_array(num)) num = bignum(num);
    if (is_undefined(out)) out = [0, 0];
    if (num[1] >= BIGNUM_MAX_DIGITS || num[0] == 0) return bignum(num, out);
    var v = num[0] * global.__bignum_p10[num[1] + 400];
    // mantissa times 10^e can land a hair beside a whole number (1.23 * 100 = 122.99999999999999): snap within 4 ulps
    var r = floor(v + 0.5);
    if ((abs(v - r) - abs(v) * 0.0000000000000009) * __BIGNUM_SCALE <= 0) v = r;
    switch (how) {
        case 0: v = floor(v); break;
        case 1: v = ceil(v); break;
        case 2: v = floor(v + 0.5); break;
        default: v = (num[0] < 0) ? ceil(v) : floor(v); break;
    }
    return __bignum_set(out, v, 0);
}

function __bignum_parse(text) {
    if (!is_string(text)) return undefined;
    var s = string_lower(string_trim(text)), n = string_length(s);
    if (n == 0) return undefined;
    if (s == "inf" || s == "+inf" || s == "infinity") return __bignum_saturate([0, 0], 1, false);
    if (s == "-inf" || s == "-infinity") return __bignum_saturate([0, 0], -1, false);
    var p = string_pos("e", s);
    var mant = (p > 0) ? string_copy(s, 1, p - 1) : s;
    var ex = (p > 0) ? string_delete(s, 1, p) : "0";
    if (!__bignum_is_decimal(mant, true) || !__bignum_is_decimal(ex, false) || string_length(ex) > 18) return undefined;
    if (string_char_at(mant, 1) == "+") mant = string_delete(mant, 1, 1);
    if (string_char_at(ex, 1) == "+") ex = string_delete(ex, 1, 1);
    if (string_char_at(mant, 1) == ".") mant = "0" + mant;
    else if (string_copy(mant, 1, 2) == "-.") mant = "-0" + string_delete(mant, 1, 1);
    if (string_char_at(mant, string_length(mant)) == ".") mant += "0";
    var e = real(ex);
    if (string_length(mant) <= 40) return __bignum_set([0, 0], real(mant), e);
    // a long run of digits: keep the first 18 that count and move the point
    var neg = string_char_at(mant, 1) == "-";
    var t = string_replace(string_replace(mant, "-", ""), "+", "");
    var dot = string_pos(".", t);
    if (dot == 0) dot = string_length(t) + 1;
    else t = string_delete(t, dot, 1);
    var first = 1, len = string_length(t);
    while (first <= len && string_char_at(t, first) == "0") first++;
    if (first > len) return [0, 0];
    var take = min(18, len - first + 1);
    var v = real(string_copy(t, first, take));
    return __bignum_set([0, 0], neg ? -v : v, e + (dot - first - take));
}

/// Digits with an optional sign, and (if allowed) one point; at least one digit.
function __bignum_is_decimal(s, point_ok) {
    var n = string_length(s), i = 1, digits = 0, dots = 0, c;
    if (n > 0) {
        c = string_char_at(s, 1);
        if (c == "-" || c == "+") i = 2;
    }
    for (; i <= n; i++) {
        c = ord(string_char_at(s, i));
        if (c >= 48 && c <= 57) digits++;
        else if (c == 46 && point_ok && dots == 0) dots++;
        else return false;
    }
    return digits > 0;
}

/// The digits of a whole number below 2^53 (with "-" when negative), made with exact operations only.
function __bignum_whole_text(v) {
    var neg = v < 0;
    if (neg) v = -v;
    var s = "", d;
    do {
        d = v mod 10;
        s = chr(48 + d) + s;
        v = (v - d) / 10;
    } until (v < 1);
    return neg ? "-" + s : s;
}

/// v >= 0 with exactly `decimals` decimals, rounding halves up; `trim` drops trailing zeros. The same text on every platform.
function __bignum_fixed(v, decimals, trim) {
    var sc = global.__bignum_p10[decimals + 400];
    var n = floor(v * sc + 0.5);
    var f = n mod sc;
    var t = __bignum_whole_text((n - f) / sc);
    if (decimals <= 0) return t;
    var ft = __bignum_whole_text(f);
    ft = string_repeat("0", decimals - string_length(ft)) + ft;
    if (trim) {
        var k = string_length(ft);
        while (k > 0 && string_char_at(ft, k) == "0") k--;
        if (k == 0) return t;
        ft = string_copy(ft, 1, k);
    }
    return t + "." + ft;
}

function __bignum_format(num, decimals, style) {
    if (!is_array(num)) num = bignum(num);
    var m = num[0], e = num[1];
    if (m == 0) return "0";
    decimals = clamp(floor(decimals), 0, 12);
    var sgn = (m < 0) ? "-" : "", a = abs(m);
    var sc = global.__bignum_p10[decimals + 400];
    if (e < 3 && e >= -decimals) {
        // plain, if it rounds to less than 1000 and to more than 0
        var v = a * global.__bignum_p10[e + 400];
        var n = floor(v * sc + 0.5);
        if (n < 1000 * sc) {
            if (n >= 1) return sgn + __bignum_fixed(v, decimals, true);
        } else {
            a = 1;  // 999.995 and up rounds to 1000: the same as 1e3
            e = 3;
        }
    }
    if (e < 3) style = BIGNUM_STYLE_SCIENTIFIC;  // tiny numbers
    var g, r, d, word;
    switch (style) {
        case BIGNUM_STYLE_SHORT:
        case BIGNUM_STYLE_WORDS:
            g = floor(e / 3);
            word = (style == BIGNUM_STYLE_SHORT) ? bignum_suffix(g) : bignum_word(g);
            if (word == "") return sgn + __bignum_sci(a, e, decimals);
            r = e - 3 * g;
            d = a * global.__bignum_p10[r + 400];
            if (floor(d * sc + 0.5) >= 1000 * sc) {
                // 999.996K shows as 1.00M
                g += 1;
                word = (style == BIGNUM_STYLE_SHORT) ? bignum_suffix(g) : bignum_word(g);
                if (word == "") return sgn + __bignum_sci(a, e, decimals);
                d = a * global.__bignum_p10[r - 3 + 400];
            }
            return sgn + __bignum_fixed(d, decimals, false) + ((style == BIGNUM_STYLE_SHORT) ? word : " " + word);
        case BIGNUM_STYLE_ENGINEERING:
            g = floor(e / 3);
            r = e - 3 * g;
            d = a * global.__bignum_p10[r + 400];
            if (floor(d * sc + 0.5) >= 1000 * sc) {
                g += 1;
                d = a * global.__bignum_p10[r - 3 + 400];
            }
            return sgn + __bignum_fixed(d, decimals, false) + "e" + __bignum_whole_text(3 * g);
        default:
            return sgn + __bignum_sci(a, e, decimals);
    }
}

function __bignum_sci(a, e, decimals) {
    var sc = global.__bignum_p10[decimals + 400];
    if (floor(a * sc + 0.5) >= 10 * sc) {
        a = 1;
        e += 1;
    }
    return __bignum_fixed(a, decimals, false) + "e" + __bignum_whole_text(e);
}
