// GMBigNum exact integers: whole numbers of any size, every digit kept. Uses GMBigNum by Kaguva Games.
//
// A big integer is plain text in decimal: "-123456789012345678901234567890". Save it, show it, use it as a map key or
// compare it with == (two equal big integers are always the same text). Every function takes big integers, digit
// strings in any form ("+0042", "1.5e30"), plain whole numbers, int64 and bignums, and returns big integers.
//
// The work is done by the GMBigNum extension (C++; WebAssembly on HTML5): 10 to 100 times faster than GML, and much
// more for long numbers. Where the extension isn't there (or until its WebAssembly part has loaded on HTML5),
// the same answers come from pure GML (structs of digit groups below), so a game never depends on it.

#macro __BIGNUM_INT_BASE 10000000
#macro __BIGNUM_INT_DIGITS 7

// 2: not known yet, 1: native, 0: GML only
global.__bignum_int_mode = 2;
global.__bignum_int_gml = false;
// Fewer digits than this (all inputs together) are worked out in GML: where a call into the extension costs much
// (Android, where GameMaker goes through Java), short numbers are quicker in GML. 0 where calls are cheap.
global.__bignum_int_min = 0;

// ---- making big integers ----------------------------------------------------------------------------------------------

/// @func bignum_int([value])
/// @desc A big integer from a whole number (a fraction is cut off towards 0), an int64, a string of digits ("-123456789012345678901234567890", also "1.5e30"), a bignum (its whole part) or another big integer. A string that isn't a number gives "0" (bignum_int_from_string tells you instead).
/// @returns {string} the big integer
function bignum_int(value = 0) {
    if (is_string(value)) {
        var r = bignum_int_from_string(value);
        return is_undefined(r) ? "0" : r;
    }
    return __bignum_int_text(value);
}

/// @func bignum_int_from_string(text, [fallback])
/// @desc Reads a whole number written in digits, with an optional sign, such as "-1234567890123456789012345" (spaces around it are ignored). "1.5e30" and "12e3" work too; a fraction is cut off.
/// @returns {string} the big integer, or `fallback` (undefined) when the text isn't a number
function bignum_int_from_string(text, fallback = undefined) {
    if (!is_string(text)) return fallback;
    if (__bignum_int_native_for(string_length(text))) {
        var r = __bignum_native_parse(text);
        return (r == "") ? fallback : r;
    }
    var g = __bignum_int_parse(text);
    return is_undefined(g) ? fallback : __bignum_intg_to_string(g);
}

/// @func bignum_int_to_string(num)
/// @desc Every digit, with "-" in front when negative: for showing and for saving. The same as bignum_int(num).
/// @returns {string}
function bignum_int_to_string(num) {
    return bignum_int(num);
}

/// @func bignum_int_format(num, [separator])
/// @desc Every digit in groups of three: 1,234,567,890.
/// @returns {string}
function bignum_int_format(num, separator = ",") {
    var t = __bignum_int_arg(num);
    if (__bignum_int_native_for(string_length(t))) return __bignum_int_check(__bignum_native_format(t, separator));
    return __bignum_intg_format(__bignum_intg_of(t), separator);
}

/// @func bignum_int_to_real(num)
/// @desc The nearest GameMaker number. Beyond about 1.8e308 it is infinity.
/// @returns {real}
function bignum_int_to_real(num) {
    return __bignum_intg_to_real(__bignum_intg_of(__bignum_int_arg(num)));
}

/// @func bignum_int_to_bignum(num, [out])
/// @desc The big integer as a (fast) bignum, with its first 16 or so digits.
/// @returns {array}
function bignum_int_to_bignum(num, out = undefined) {
    return __bignum_intg_to_bignum(__bignum_intg_of(__bignum_int_arg(num)), out);
}

/// @func bignum_int_is(value)
/// @desc Whether a value is a big integer: text of a whole number in its plain form ("42", not "042" or 42).
/// @returns {bool}
function bignum_int_is(value) {
    if (!is_string(value)) return false;
    var r = bignum_int_from_string(value);
    return !is_undefined(r) && r == value;
}

/// @func bignum_int_digits(num)
/// @desc How many decimal digits |num| has (1 for 0).
/// @returns {real}
function bignum_int_digits(num) {
    var t = __bignum_int_text(num);
    return string_length(t) - ((string_char_at(t, 1) == "-") ? 1 : 0);
}

// ---- arithmetic -------------------------------------------------------------------------------------------------------

/// @func bignum_int_add(a, b)
/// @desc a + b.
/// @returns {string}
function bignum_int_add(a, b) {
    a = __bignum_int_arg(a);
    b = __bignum_int_arg(b);
    if (__bignum_int_native_for(string_length(a) + string_length(b))) return __bignum_int_check(__bignum_native_add(a, b));
    return __bignum_intg_to_string(__bignum_intg_add(__bignum_intg_of(a), __bignum_intg_of(b)));
}

/// @func bignum_int_sub(a, b)
/// @desc a - b.
/// @returns {string}
function bignum_int_sub(a, b) {
    a = __bignum_int_arg(a);
    b = __bignum_int_arg(b);
    if (__bignum_int_native_for(string_length(a) + string_length(b))) return __bignum_int_check(__bignum_native_sub(a, b));
    return __bignum_intg_to_string(__bignum_intg_sub(__bignum_intg_of(a), __bignum_intg_of(b)));
}

/// @func bignum_int_mul(a, b)
/// @desc a * b.
/// @returns {string}
function bignum_int_mul(a, b) {
    a = __bignum_int_arg(a);
    b = __bignum_int_arg(b);
    if (__bignum_int_native_for(string_length(a) + string_length(b))) return __bignum_int_check(__bignum_native_mul(a, b));
    return __bignum_intg_to_string(__bignum_intg_mul(__bignum_intg_of(a), __bignum_intg_of(b)));
}

/// @func bignum_int_divmod(a, b)
/// @desc [a div b, a mod b], cut towards 0 like GameMaker's div and mod: the remainder has a's sign. Dividing by 0 is an error.
/// @returns {array} [quotient, remainder]
function bignum_int_divmod(a, b) {
    a = __bignum_int_arg(a);
    b = __bignum_int_arg(b);
    if (__bignum_int_native_for(string_length(a) + string_length(b))) return [__bignum_int_check(__bignum_native_div(a, b)), __bignum_int_check(__bignum_native_mod(a, b))];
    var qr = __bignum_intg_divmod(__bignum_intg_of(a), __bignum_intg_of(b));
    return [__bignum_intg_to_string(qr[0]), __bignum_intg_to_string(qr[1])];
}

/// @func bignum_int_div(a, b)
/// @desc a div b: the quotient cut towards 0 (7 div 2 = 3, -7 div 2 = -3).
/// @returns {string}
function bignum_int_div(a, b) {
    a = __bignum_int_arg(a);
    b = __bignum_int_arg(b);
    if (__bignum_int_native_for(string_length(a) + string_length(b))) return __bignum_int_check(__bignum_native_div(a, b));
    var qr = __bignum_intg_divmod(__bignum_intg_of(a), __bignum_intg_of(b));
    return __bignum_intg_to_string(qr[0]);
}

/// @func bignum_int_mod(a, b)
/// @desc a mod b: the remainder, with a's sign (-7 mod 2 = -1).
/// @returns {string}
function bignum_int_mod(a, b) {
    a = __bignum_int_arg(a);
    b = __bignum_int_arg(b);
    if (__bignum_int_native_for(string_length(a) + string_length(b))) return __bignum_int_check(__bignum_native_mod(a, b));
    var qr = __bignum_intg_divmod(__bignum_intg_of(a), __bignum_intg_of(b));
    return __bignum_intg_to_string(qr[1]);
}

/// @func bignum_int_pow(num, power)
/// @desc num to a whole power of 0 or more (a plain number).
/// @returns {string}
function bignum_int_pow(num, p) {
    num = __bignum_int_arg(num);
    p = floor(real(p));
    if (p < 0) throw "GMBigNum: bignum_int_pow needs a power of 0 or more";
    if (__bignum_int_native_for(string_length(num) * p)) return __bignum_int_check(__bignum_native_pow(num, p));
    return __bignum_intg_to_string(__bignum_intg_pow(__bignum_intg_of(num), p));
}

/// @func bignum_int_neg(num)
/// @desc -num.
/// @returns {string}
function bignum_int_neg(num) {
    var t = __bignum_int_text(num);
    if (t == "0") return t;
    return (string_char_at(t, 1) == "-") ? string_delete(t, 1, 1) : "-" + t;
}

/// @func bignum_int_abs(num)
/// @desc |num|.
/// @returns {string}
function bignum_int_abs(num) {
    var t = __bignum_int_text(num);
    return (string_char_at(t, 1) == "-") ? string_delete(t, 1, 1) : t;
}

/// @func bignum_int_sqrt(num)
/// @desc The whole square root, rounded down. Negative num is an error.
/// @returns {string}
function bignum_int_sqrt(num) {
    num = __bignum_int_arg(num);
    if (__bignum_int_native_for(string_length(num))) return __bignum_int_check(__bignum_native_sqrt(num));
    return __bignum_intg_to_string(__bignum_intg_sqrt(__bignum_intg_of(num)));
}

/// @func bignum_int_gcd(a, b)
/// @desc The greatest common divisor (0 or more).
/// @returns {string}
function bignum_int_gcd(a, b) {
    a = __bignum_int_arg(a);
    b = __bignum_int_arg(b);
    if (__bignum_int_native_for(string_length(a) + string_length(b))) return __bignum_int_check(__bignum_native_gcd(a, b));
    return __bignum_intg_to_string(__bignum_intg_gcd(__bignum_intg_of(a), __bignum_intg_of(b)));
}

/// @func bignum_int_factorial(n)
/// @desc n! for a whole number n from 0 to 1000000 (1 * 2 * ... * n).
/// @returns {string}
function bignum_int_factorial(n) {
    n = floor(real(n));
    if (n < 0 || n > 1000000) throw "GMBigNum: bignum_int_factorial needs a whole number from 0 to 1000000";
    if (__bignum_int_native_for(n * 2)) return __bignum_int_check(__bignum_native_factorial(n));
    return __bignum_intg_to_string(__bignum_intg_factorial(n));
}

// ---- comparing --------------------------------------------------------------------------------------------------------

/// @func bignum_int_cmp(a, b)
/// @desc -1 when a < b, 0 when equal, 1 when a > b.
/// @returns {real}
function bignum_int_cmp(a, b) {
    // comparing plain text in GML is quick: native only where calls cost little
    if (__bignum_int_native() && global.__bignum_int_min == 0) {
        var r = __bignum_native_cmp(__bignum_int_arg(a), __bignum_int_arg(b));
        if (r == -2) throw "GMBigNum: " + __bignum_native_last_error();
        return r;
    }
    a = __bignum_int_text(a);
    b = __bignum_int_text(b);
    if (a == b) return 0;
    // plain forms: the sign, then the length, then the digits decide
    var na = string_char_at(a, 1) == "-", nb = string_char_at(b, 1) == "-";
    if (na != nb) return na ? -1 : 1;
    var la = string_length(a), lb = string_length(b);
    var c = (la != lb) ? ((la > lb) ? 1 : -1) : ((a > b) ? 1 : -1);  // same length: text order is number order
    return na ? -c : c;
}

/// @func bignum_int_eq(a, b)
/// @desc a == b.
/// @returns {bool}
function bignum_int_eq(a, b) {
    return bignum_int_cmp(a, b) == 0;
}

/// @func bignum_int_lt(a, b)
/// @desc a < b.
/// @returns {bool}
function bignum_int_lt(a, b) {
    return bignum_int_cmp(a, b) < 0;
}

/// @func bignum_int_lte(a, b)
/// @desc a <= b.
/// @returns {bool}
function bignum_int_lte(a, b) {
    return bignum_int_cmp(a, b) <= 0;
}

/// @func bignum_int_gt(a, b)
/// @desc a > b.
/// @returns {bool}
function bignum_int_gt(a, b) {
    return bignum_int_cmp(a, b) > 0;
}

/// @func bignum_int_gte(a, b)
/// @desc a >= b.
/// @returns {bool}
function bignum_int_gte(a, b) {
    return bignum_int_cmp(a, b) >= 0;
}

/// @func bignum_int_sign(num)
/// @desc -1, 0 or 1.
/// @returns {real}
function bignum_int_sign(num) {
    var t = __bignum_int_text(num);
    if (t == "0") return 0;
    return (string_char_at(t, 1) == "-") ? -1 : 1;
}

/// @func bignum_int_is_zero(num)
/// @desc Whether num is 0.
/// @returns {bool}
function bignum_int_is_zero(num) {
    return __bignum_int_text(num) == "0";
}

/// @func bignum_int_is_even(num)
/// @desc Whether num is even.
/// @returns {bool}
function bignum_int_is_even(num) {
    var t = __bignum_int_text(num);
    return (ord(string_char_at(t, string_length(t))) mod 2) == 0;
}

// ---- native or GML ----------------------------------------------------------------------------------------------------

/// @func bignum_int_is_native()
/// @desc Whether big integers are worked out by the extension's native code (true) or in GML (false). On HTML5 it turns true a moment after the game starts, once the WebAssembly part has loaded. On Android, where each call into the extension costs about 0.2 ms, numbers of fewer than 250 digits (all inputs together) are still worked out in GML, which is quicker for them.
/// @returns {bool}
function bignum_int_is_native() {
    return __bignum_int_native();
}

/// @func bignum_int_use_gml(enable)
/// @desc true makes every big integer be worked out in GML, even where the native code is there (for tests and comparisons); false goes back to native when it is there. The answers are the same either way.
/// @returns {undefined}
function bignum_int_use_gml(enable) {
    global.__bignum_int_gml = enable;
    global.__bignum_int_mode = 2;
}

// ---- inside -----------------------------------------------------------------------------------------------------------

function __bignum_int_native() {
    if (global.__bignum_int_mode == 1) return true;
    if (global.__bignum_int_mode == 0 || global.__bignum_int_gml) return false;
    try {
        if (__bignum_native_ready()) {
            global.__bignum_int_mode = 1;
            // one call costs about 1 us on desktops, iOS and in browsers, and about 200 us on Android
            global.__bignum_int_min = (os_type == os_android) ? 250 : 0;
        }
    } catch (e) {
        global.__bignum_int_mode = 0;  // no native part on this platform
    }
    return global.__bignum_int_mode == 1;
}

/// Whether to use the native part for inputs of `digits` digits in all.
function __bignum_int_native_for(digits) {
    return __bignum_int_native() && digits >= global.__bignum_int_min;
}

/// Any value a function takes, as text for the native part: text passes as it is (the native part reads every form).
function __bignum_int_arg(v) {
    if (is_string(v)) return v;
    return __bignum_int_text(v);
}

/// The plain text of any value a function takes. Text in plain form passes as it is; other text is read.
function __bignum_int_text(v) {
    if (is_string(v)) {
        // the plain form: "0", or digits without a leading 0, maybe after "-" (the common case: no work)
        var n = string_length(v), c = string_char_at(v, 1), from = (c == "-") ? 2 : 1;
        if (n > 0 && string_digits(v) == string_delete(v, 1, from - 1) && n >= from
            && (string_char_at(v, from) != "0" || (n == 1))) return v;
        var r = bignum_int_from_string(v);
        if (is_undefined(r)) throw "GMBigNum: not a whole number: \"" + string_copy(v, 1, 40) + "\"";
        return r;
    }
    if (is_array(v)) return __bignum_intg_to_string(__bignum_int_from_bignum(v));
    if (is_struct(v)) return __bignum_intg_to_string(v);
    if (is_undefined(v)) return "0";
    if (is_int64(v)) return string(v);
    if (!is_numeric(v)) throw "GMBigNum: a big integer needs a number, a string, a bignum or a big integer, not " + typeof(v);
    v = real(v);
    if (abs(v) < 9007199254740992.0) return __bignum_whole_text((v < 0) ? -floor(-v) : floor(v));
    return __bignum_intg_to_string(__bignum_int_from_real(v));
}

/// Plain text as the GML struct.
function __bignum_intg_of(t) {
    var r = __bignum_int_parse(t);
    if (is_undefined(r)) throw "GMBigNum: not a whole number: \"" + string_copy(t, 1, 40) + "\"";
    return r;
}

/// "" from the native part is an error (division by zero, a negative square root, too many digits).
function __bignum_int_check(r) {
    if (r == "") throw "GMBigNum: " + __bignum_native_last_error();
    return r;
}

// ---- the pure GML big integers ------------------------------------------------------------------------------------------
// A struct { s: sign (-1, 0 or 1), d: [limbs] }: the digits in groups of seven (base 10,000,000), the lowest group first.
// Products of two groups stay below 2^53, so every step is an exact GameMaker number on every platform.

function __bignum_intg(value = 0) {
    if (is_struct(value)) {
        var n = array_length(value.d), d = array_create(n);
        array_copy(d, 0, value.d, 0, n);
        return { s: value.s, d: d };
    }
    if (is_string(value)) {
        var r = __bignum_int_parse(value);
        return is_undefined(r) ? { s: 0, d: [] } : r;
    }
    if (is_array(value)) return __bignum_int_from_bignum(value);
    if (is_undefined(value)) return { s: 0, d: [] };
    if (is_int64(value)) return __bignum_int_parse(string(value));
    if (!is_numeric(value)) throw "GMBigNum: __bignum_intg() needs a number, a string, a bignum or a big integer, not " + typeof(value);
    return __bignum_int_from_real(real(value));
}

function __bignum_intg_to_string(num) {
    if (!is_struct(num)) num = __bignum_intg(num);
    var d = num.d, n = array_length(d);
    if (n == 0) return "0";
    var s = (num.s < 0) ? "-" + string(d[n - 1]) : string(d[n - 1]), i, t;
    for (i = n - 2; i >= 0; i--) {
        t = string(d[i] + __BIGNUM_INT_BASE);  // 1 then seven digits
        s += string_delete(t, 1, 1);
    }
    return s;
}

function __bignum_intg_format(num, separator = ",") {
    var t = __bignum_intg_to_string(num), neg = string_char_at(t, 1) == "-";
    if (neg) t = string_delete(t, 1, 1);
    var n = string_length(t), head = n mod 3, s = "", i;
    if (head == 0) head = 3;
    s = string_copy(t, 1, head);
    for (i = head + 1; i <= n; i += 3) s += separator + string_copy(t, i, 3);
    return neg ? "-" + s : s;
}

function __bignum_intg_to_real(num) {
    if (!is_struct(num)) num = __bignum_intg(num);
    var n = array_length(num.d);
    if (n == 0) return 0;
    if (n <= 2) return num.s * ((n == 1) ? num.d[0] : num.d[1] * __BIGNUM_INT_BASE + num.d[0]);
    if (n > 44) return num.s * infinity;
    // reading the digits rounds once, to the nearest number
    return real(__bignum_intg_to_string(num));
}

function __bignum_intg_to_bignum(num, out = undefined) {
    if (!is_struct(num)) num = __bignum_intg(num);
    if (is_undefined(out)) out = [0, 0];
    var d = num.d, n = array_length(d), v = 0, i;
    if (n == 0) return bignum_make(0, 0, out);
    // the top four groups (22 digits or more) as a number
    for (i = n - 1; i >= max(0, n - 4); i--) v = v * __BIGNUM_INT_BASE + d[i];
    return bignum_make(num.s * v, __BIGNUM_INT_DIGITS * max(0, n - 4), out);
}

function __bignum_intg_add(a, b) {
    if (!is_struct(a)) a = __bignum_intg(a);
    if (!is_struct(b)) b = __bignum_intg(b);
    return __bignum_int_add_signed(a.s, a.d, b.s, b.d);
}

function __bignum_intg_sub(a, b) {
    if (!is_struct(a)) a = __bignum_intg(a);
    if (!is_struct(b)) b = __bignum_intg(b);
    return __bignum_int_add_signed(a.s, a.d, -b.s, b.d);
}

function __bignum_intg_mul(a, b) {
    if (!is_struct(a)) a = __bignum_intg(a);
    if (!is_struct(b)) b = __bignum_intg(b);
    if (a.s == 0 || b.s == 0) return { s: 0, d: [] };
    var d;
    if (array_length(b.d) == 1) d = __bignum_int_mul_small(a.d, b.d[0]);
    else if (array_length(a.d) == 1) d = __bignum_int_mul_small(b.d, a.d[0]);
    else d = __bignum_int_mul_mag(a.d, b.d);
    return { s: a.s * b.s, d: d };
}

function __bignum_intg_divmod(a, b) {
    if (!is_struct(a)) a = __bignum_intg(a);
    if (!is_struct(b)) b = __bignum_intg(b);
    if (b.s == 0) throw "GMBigNum: __bignum_intg division by zero";
    var qr = __bignum_int_divmod_mag(a.d, b.d);
    var q = qr[0], r = qr[1];
    return [{ s: (array_length(q) == 0) ? 0 : a.s * b.s, d: q }, { s: (array_length(r) == 0) ? 0 : a.s, d: r }];
}

function __bignum_intg_div(a, b) {
    var qr = __bignum_intg_divmod(a, b);
    return qr[0];
}

function __bignum_intg_mod(a, b) {
    var qr = __bignum_intg_divmod(a, b);
    return qr[1];
}

function __bignum_intg_pow(num, p) {
    if (!is_struct(num)) num = __bignum_intg(num);
    p = floor(real(p));
    if (p < 0) throw "GMBigNum: __bignum_intg_pow needs a power of 0 or more";
    var r = { s: 1, d: [1] }, b = num;
    while (p > 0) {
        if ((p - 2 * floor(p / 2)) != 0) r = __bignum_intg_mul(r, b);
        p = floor(p / 2);
        if (p > 0) b = __bignum_intg_mul(b, b);
    }
    return r;
}

function __bignum_intg_abs(num) {
    var r = __bignum_intg(num);
    r.s = abs(r.s);
    return r;
}

function __bignum_intg_sqrt(num) {
    if (!is_struct(num)) num = __bignum_intg(num);
    if (num.s < 0) throw "GMBigNum: __bignum_intg_sqrt of a negative number";
    if (num.s == 0) return { s: 0, d: [] };
    // start above the root (from the fast bignum's root), then Newton steps down
    var r = __bignum_intg_add(__bignum_intg(bignum_mul(bignum_sqrt(__bignum_intg_to_bignum(num)), 1.0000001)), 1), nx;
    while (true) {
        nx = __bignum_int_halve(__bignum_intg_add(r, __bignum_intg_div(num, r)));
        if (__bignum_intg_cmp(nx, r) >= 0) break;
        r = nx;
    }
    return r;
}

function __bignum_intg_gcd(a, b) {
    a = __bignum_intg_abs(a);
    b = __bignum_intg_abs(b);
    while (b.s != 0) {
        var r = __bignum_intg_mod(a, b);
        a = b;
        b = r;
    }
    return a;
}

function __bignum_intg_factorial(n) {
    n = floor(real(n));
    var d = [1], k;
    for (k = 2; k <= n; k++) {
        if (k < __BIGNUM_INT_BASE) d = __bignum_int_mul_small(d, k);
        else d = __bignum_int_mul_mag(d, __bignum_intg(k).d);
    }
    return { s: 1, d: d };
}

function __bignum_intg_cmp(a, b) {
    if (!is_struct(a)) a = __bignum_intg(a);
    if (!is_struct(b)) b = __bignum_intg(b);
    if (a.s != b.s) return (a.s > b.s) ? 1 : -1;
    if (a.s == 0) return 0;
    return a.s * __bignum_int_cmp_mag(a.d, b.d);
}

// limbs -----------------------------------------------------------------------------------------------------------

function __bignum_int_add_signed(as, ad, bs, bd) {
    if (bs == 0) return { s: as, d: __bignum_int_copy(ad) };
    if (as == 0) return { s: bs, d: __bignum_int_copy(bd) };
    if (as == bs) return { s: as, d: __bignum_int_add_mag(ad, bd) };
    var c = __bignum_int_cmp_mag(ad, bd);
    if (c == 0) return { s: 0, d: [] };
    if (c > 0) return { s: as, d: __bignum_int_sub_mag(ad, bd) };
    return { s: bs, d: __bignum_int_sub_mag(bd, ad) };
}

function __bignum_int_copy(a) {
    var n = array_length(a), d = array_create(n);
    array_copy(d, 0, a, 0, n);
    return d;
}

function __bignum_int_trim(d) {
    var n = array_length(d);
    while (n > 0 && d[n - 1] == 0) n--;
    if (n < array_length(d)) array_resize(d, n);
    return d;
}

function __bignum_int_cmp_mag(a, b) {
    var n = array_length(a), m = array_length(b), i;
    if (n != m) return (n > m) ? 1 : -1;
    for (i = n - 1; i >= 0; i--) {
        if (a[i] != b[i]) return (a[i] > b[i]) ? 1 : -1;
    }
    return 0;
}

function __bignum_int_add_mag(a, b) {
    var n = array_length(a), m = array_length(b), t, i, c = 0;
    if (n < m) {
        t = a; a = b; b = t;
        t = n; n = m; m = t;
    }
    var r = array_create(n + 1, 0);
    for (i = 0; i < m; i++) {
        t = a[i] + b[i] + c;
        if (t >= __BIGNUM_INT_BASE) {
            r[i] = t - __BIGNUM_INT_BASE;
            c = 1;
        } else {
            r[i] = t;
            c = 0;
        }
    }
    for (; i < n; i++) {
        t = a[i] + c;
        if (t >= __BIGNUM_INT_BASE) {
            r[i] = t - __BIGNUM_INT_BASE;
            c = 1;
        } else {
            r[i] = t;
            c = 0;
        }
    }
    if (c == 0) array_resize(r, n);
    else r[n] = 1;
    return r;
}

function __bignum_int_sub_mag(a, b) {
    var n = array_length(a), m = array_length(b), r = array_create(n, 0), t, i, c = 0;
    for (i = 0; i < m; i++) {
        t = a[i] - b[i] - c;
        if (t < 0) {
            r[i] = t + __BIGNUM_INT_BASE;
            c = 1;
        } else {
            r[i] = t;
            c = 0;
        }
    }
    for (; i < n; i++) {
        t = a[i] - c;
        if (t < 0) {
            r[i] = t + __BIGNUM_INT_BASE;
            c = 1;
        } else {
            r[i] = t;
            c = 0;
        }
    }
    return __bignum_int_trim(r);
}

function __bignum_int_mul_small(a, k) {
    var n = array_length(a), r = array_create(n + 1, 0), c = 0, t, v, i;
    for (i = 0; i < n; i++) {
        t = a[i] * k + c;
        v = t mod __BIGNUM_INT_BASE;  // mod of whole numbers is exact everywhere; t / BASE might round
        r[i] = v;
        c = (t - v) / __BIGNUM_INT_BASE;
    }
    r[n] = c;
    return __bignum_int_trim(r);
}

function __bignum_int_mul_mag(a, b) {
    var n = array_length(a), m = array_length(b);
    if (n < m) {
        var t0 = a; a = b; b = t0;
        t0 = n; n = m; m = t0;
    }
    if (m >= 48) return __bignum_int_karatsuba(a, b);
    var r = array_create(n + m, 0), i, j, bj, rows = 0;
    // the shorter number in the outer loop: fewer carry passes
    for (j = 0; j < m; j++) {
        bj = b[j];
        if (bj != 0) {
            for (i = 0; i < n; i++) r[i + j] += a[i] * bj;
            rows++;
            if (rows == 64) {
                __bignum_int_carry(r);
                rows = 0;
            }
        }
    }
    __bignum_int_carry(r);
    return __bignum_int_trim(r);
}

function __bignum_int_carry(r) {
    var n = array_length(r), c = 0, t, v, k;
    for (k = 0; k < n; k++) {
        t = r[k] + c;
        if (t < __BIGNUM_INT_BASE) {
            r[@ k] = t;
            c = 0;
        } else {
            v = t mod __BIGNUM_INT_BASE;
            r[@ k] = v;
            c = (t - v) / __BIGNUM_INT_BASE;
        }
    }
}

function __bignum_int_karatsuba(a, b) {
    var n = array_length(a), m = array_length(b);
    var h = floor(max(n, m) / 2);
    if (m <= h) {
        // b is short: split a only
        var alo = __bignum_int_slice(a, 0, h), ahi = __bignum_int_slice(a, h, n);
        return __bignum_int_add_mag(__bignum_int_mul_mag(alo, b), __bignum_int_shift(__bignum_int_mul_mag(ahi, b), h));
    }
    var a0 = __bignum_int_slice(a, 0, h), a1 = __bignum_int_slice(a, h, n);
    var b0 = __bignum_int_slice(b, 0, h), b1 = __bignum_int_slice(b, h, m);
    var z0 = __bignum_int_mul_any(a0, b0);
    var z2 = __bignum_int_mul_any(a1, b1);
    var z1 = __bignum_int_mul_any(__bignum_int_add_mag(a0, a1), __bignum_int_add_mag(b0, b1));
    z1 = __bignum_int_sub_mag(__bignum_int_sub_mag(z1, z0), z2);
    return __bignum_int_add_mag(__bignum_int_add_mag(z0, __bignum_int_shift(z1, h)), __bignum_int_shift(z2, 2 * h));
}

function __bignum_int_mul_any(a, b) {
    if (array_length(a) == 0 || array_length(b) == 0) return [];
    return __bignum_int_mul_mag(a, b);
}

function __bignum_int_slice(a, from, to) {
    to = min(to, array_length(a));
    if (to <= from) return [];
    var d = array_create(to - from);
    array_copy(d, 0, a, from, to - from);
    return __bignum_int_trim(d);
}

function __bignum_int_shift(a, limbs) {
    var n = array_length(a);
    if (n == 0) return [];
    var d = array_create(n + limbs, 0);
    array_copy(d, limbs, a, 0, n);
    return d;
}

function __bignum_int_divmod_small(a, k) {
    var n = array_length(a), q = array_create(n, 0), r = 0, t, v, i;
    for (i = n - 1; i >= 0; i--) {
        t = r * __BIGNUM_INT_BASE + a[i];
        v = t mod k;
        q[i] = (t - v) / k;
        r = v;
    }
    return [__bignum_int_trim(q), r];
}

function __bignum_int_halve(num) {
    var qr = __bignum_int_divmod_small(num.d, 2);
    return { s: (array_length(qr[0]) == 0) ? 0 : num.s, d: qr[0] };
}

function __bignum_int_divmod_mag(a, b) {
    var n = array_length(b);
    if (__bignum_int_cmp_mag(a, b) < 0) return [[], __bignum_int_copy(a)];
    if (n == 1) {
        var qs = __bignum_int_divmod_small(a, b[0]);
        return [qs[0], (qs[1] == 0) ? [] : [qs[1]]];
    }
    var B = __BIGNUM_INT_BASE, la = array_length(a);
    var r = array_create(la + 1, 0);
    array_copy(r, 0, a, 0, la);
    var q = array_create(la - n + 1, 0);
    var den = b[n - 1] * B + b[n - 2] + ((n >= 3) ? b[n - 3] / B : 0);
    var k, j, t, v, qh, borrow, c, ge;
    for (k = la - n; k >= 0; k--) {
        qh = floor((r[k + n] * B * B + r[k + n - 1] * B + r[k + n - 2]) / den);
        qh = clamp(qh, 0, B - 1);
        if (qh > 0) {
            borrow = 0;
            for (j = 0; j < n; j++) {
                t = r[k + j] - qh * b[j] - borrow;
                v = t mod B;
                if (v < 0) v += B;
                borrow = (v - t) / B;
                r[k + j] = v;
            }
            r[k + n] -= borrow;
        }
        while (r[k + n] < 0) {  // guessed too high: add the divisor back
            qh -= 1;
            c = 0;
            for (j = 0; j < n; j++) {
                t = r[k + j] + b[j] + c;
                if (t >= B) {
                    r[k + j] = t - B;
                    c = 1;
                } else {
                    r[k + j] = t;
                    c = 0;
                }
            }
            r[k + n] += c;
        }
        while (true) {  // guessed too low: take the divisor away again
            ge = true;
            if (r[k + n] == 0) {
                for (j = n - 1; j >= 0; j--) {
                    if (r[k + j] != b[j]) {
                        ge = r[k + j] > b[j];
                        break;
                    }
                }
            }
            if (!ge) break;
            qh += 1;
            c = 0;
            for (j = 0; j < n; j++) {
                t = r[k + j] - b[j] - c;
                if (t < 0) {
                    r[k + j] = t + B;
                    c = 1;
                } else {
                    r[k + j] = t;
                    c = 0;
                }
            }
            r[k + n] -= c;
        }
        q[k] = qh;
    }
    return [__bignum_int_trim(q), __bignum_int_trim(r)];
}

function __bignum_int_from_real(v) {
    if (is_nan(v) || is_infinity(v)) throw "GMBigNum: __bignum_intg() of " + string(v);
    var neg = v < 0;
    v = (v < 0) ? -floor(-v) : floor(v);
    if (neg) v = -v;
    if (v < 1) return { s: 0, d: [] };
    var d = [], r, s = neg ? -1 : 1;
    if (v < 9007199254740992.0) {
        while (v >= 1) {
            r = v mod __BIGNUM_INT_BASE;
            array_push(d, r);
            v = (v - r) / __BIGNUM_INT_BASE;
        }
        return { s: s, d: d };
    }
    // a double above 2^53 is K * 2^k exactly, with a whole K below 2^53
    var k = floor(log2(v)) - 52, p = power(2, k), K = v / p;
    if ((K - floor(K)) * __BIGNUM_SCALE != 0) {
        k -= 1;
        p = power(2, k);
        K = v / p;
    }
    var r2 = __bignum_intg_mul(__bignum_int_from_real(K), __bignum_intg_pow(2, k));
    r2.s = s;
    return r2;
}

function __bignum_int_from_bignum(num) {
    var m = num[0], e = num[1];
    if (m == 0 || e < 0) return { s: 0, d: [] };
    if (e < 15) return __bignum_int_from_real(bignum_to_real(bignum_trunc(num)));
    // the first 15 digits, then zeros
    var digits = __bignum_whole_text(floor(abs(m) * 100000000000000.0 + 0.5));
    return __bignum_int_parse(((m < 0) ? "-" : "") + digits + string_repeat("0", e - 14));
}

function __bignum_int_parse(text) {
    if (!is_string(text)) return undefined;
    var s = string_lower(string_trim(text));
    var p = string_pos("e", s), ex = 0;
    if (p > 0) {
        var es = string_delete(s, 1, p);
        if (string_char_at(es, 1) == "+") es = string_delete(es, 1, 1);
        if (!__bignum_is_decimal(es, false) || string_length(es) > 9) return undefined;
        ex = real(es);
        s = string_copy(s, 1, p - 1);
    }
    if (!__bignum_is_decimal(s, true)) return undefined;
    var neg = string_char_at(s, 1) == "-";
    if (neg || string_char_at(s, 1) == "+") s = string_delete(s, 1, 1);
    var dot = string_pos(".", s);
    if (dot > 0) {
        ex -= string_length(s) - dot;  // digits after the point
        s = string_delete(s, dot, 1);
    }
    if (ex > 0) s += string_repeat("0", ex);
    else if (ex < 0) s = string_copy(s, 1, max(0, string_length(s) + ex));
    var n = string_length(s), first = 1;
    while (first <= n && string_char_at(s, first) == "0") first++;
    if (first > n) return { s: 0, d: [] };
    var d = [], hi = n, lo;
    while (hi >= first) {
        lo = max(first, hi - __BIGNUM_INT_DIGITS + 1);
        array_push(d, real(string_copy(s, lo, hi - lo + 1)));
        hi = lo - 1;
    }
    return { s: neg ? -1 : 1, d: d };
}
