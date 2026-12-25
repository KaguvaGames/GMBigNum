# GMBigNum API

Written by `tools/make_api_docs.py` from the comments in the scripts; edit those, not this file.

Parameters in [brackets] can be left out.

- A **bignum** is an array `[mantissa, exponent]`. Every function takes bignums, plain numbers and numeric strings. Functions that make a bignum take an optional last argument `out`, an existing bignum to write the answer into (it may be one of the inputs): `bignum_add(gold, income, gold)` adds in place and makes no garbage.
- A **big integer** is decimal text such as `"-1234567890123456789012345"`. Every `bignum_int_*` function takes big integers, digit strings in any form, whole numbers, int64 and bignums.

Constants: `BIGNUM_VERSION` ("1.0.0"), `BIGNUM_EXP_LIMIT` (the largest exponent, 9e15), `BIGNUM_MAX_DIGITS` (17), and the styles of `bignum_format_as`: `BIGNUM_STYLE_SHORT` (0), `BIGNUM_STYLE_SCIENTIFIC` (1), `BIGNUM_STYLE_ENGINEERING` (2), `BIGNUM_STYLE_WORDS` (3), `BIGNUM_STYLE_PLAIN` (4).

# Fast bignums (script GMBigNum_fast)

## Making numbers

### bignum

`bignum([value], [out])`

A bignum from a number, a numeric string ("1.5e300", "-42", "0.25") or another bignum (copied). No value: 0. A string that isn't a number gives 0 (bignum_from_string tells you instead). NaN gives 0; infinity gives the largest bignum.

Returns `array` the bignum

### bignum_make

`bignum_make(mantissa, exponent, [out])`

The bignum mantissa * 10^exponent. Any mantissa: it is normalised (bignum_make(250, 3) is 2.5e5). The exponent is rounded down to a whole number.

Returns `array` the bignum

### bignum_from_string

`bignum_from_string(text, [fallback])`

Reads a number written as "123", "-4.5", "1.5e300", "2E-7", "inf" or "-inf" (spaces around it are ignored). Reads what bignum_to_string writes.

Returns `array` the bignum, or `fallback` (undefined) when the text isn't a number

### bignum_to_string

`bignum_to_string(num)`

Writes a bignum as text for saving, such as "1.2345678901234567e300", that reads back to exactly the same bignum with bignum_from_string, on every platform. It uses as few digits as it can.

Returns `string`

### bignum_copy

`bignum_copy(num, [out])`

A copy of a bignum.

Returns `array` the copy

### bignum_is

`bignum_is(value)`

Whether a value looks like a bignum (an array of two numbers).

Returns `bool`

### bignum_mantissa

`bignum_mantissa(num)`

The mantissa: from 1 to just under 10 (or -10 to -1), or 0.

Returns `real`

### bignum_exponent

`bignum_exponent(num)`

The exponent: the power of ten, a whole number.

Returns `real`

### bignum_to_real

`bignum_to_real(num)`

The bignum as a GameMaker number. Above about 1.8e308 it is infinity; below about 5e-324 it is 0.

Returns `real`

## Arithmetic

### bignum_add

`bignum_add(a, b, [out])`

a + b. Like break_infinity, the sum is rounded to 15 significant digits, so adding whole numbers stays exact (1 added 100000 times is 100000).

Returns `array` the sum

### bignum_sub

`bignum_sub(a, b, [out])`

a - b (rounded to 15 significant digits, as bignum_add).

Returns `array` the difference

### bignum_mul

`bignum_mul(a, b, [out])`

a * b. A plain number for b is used as it is, with no bignum made for it.

Returns `array` the product

### bignum_div

`bignum_div(a, b, [out])`

a / b. Dividing by 0 gives 0 for 0 / 0 and the largest bignum (with a's sign) otherwise.

Returns `array` the quotient

### bignum_neg

`bignum_neg(num, [out])`

-num.

Returns `array`

### bignum_abs

`bignum_abs(num, [out])`

|num|.

Returns `array`

### bignum_recip

`bignum_recip(num, [out])`

1 / num.

Returns `array`

### bignum_sqr

`bignum_sqr(num, [out])`

num * num.

Returns `array`

## Powers, roots and logarithms

### bignum_pow

`bignum_pow(num, power, [out])`

num to a power (a number, or a bignum that fits in one). Whole powers up to 1024 are worked out by multiplying, so they keep their digits (2^10 is exactly 1024); other powers go through logarithms. A negative num needs a whole power (else 0).

Returns `array`

### bignum_pow10

`bignum_pow10(power, [out])`

10 to a power (a number). bignum_pow10(1e12) is 1e1000000000000.

Returns `array`

### bignum_exp

`bignum_exp(num, [out])`

e (2.718...) to the power num.

Returns `array`

### bignum_sqrt

`bignum_sqrt(num, [out])`

The square root. Negative num gives 0.

Returns `array`

### bignum_cbrt

`bignum_cbrt(num, [out])`

The cube root (negative num gives a negative root).

Returns `array`

### bignum_root

`bignum_root(num, n, [out])`

The n-th root: num to the power 1 / n.

Returns `array`

### bignum_log10

`bignum_log10(num)`

The base-10 logarithm, as a number: about the exponent, with the mantissa's part after the point. 0 gives -infinity; negative num gives NaN.

Returns `real`

### bignum_ln

`bignum_ln(num)`

The natural logarithm, as a number.

Returns `real`

### bignum_log2

`bignum_log2(num)`

The base-2 logarithm, as a number.

Returns `real`

### bignum_log

`bignum_log(num, base)`

The logarithm to any base (a number or a bignum), as a number.

Returns `real`

## Rounding

### bignum_floor

`bignum_floor(num, [out])`

Rounds down to a whole number. Numbers of 17 digits or more are whole already.

Returns `array`

### bignum_ceil

`bignum_ceil(num, [out])`

Rounds up to a whole number.

Returns `array`

### bignum_round

`bignum_round(num, [out])`

Rounds to the nearest whole number; halves go up (2.5 to 3, -2.5 to -2), the same on every platform.

Returns `array`

### bignum_trunc

`bignum_trunc(num, [out])`

Drops the part after the point (towards 0).

Returns `array`

## Comparing

### bignum_cmp

`bignum_cmp(a, b)`

-1 when a < b, 0 when they are equal, 1 when a > b. Exact: no epsilon.

Returns `real`

### bignum_eq

`bignum_eq(a, b)`

a == b, exactly.

Returns `bool`

### bignum_neq

`bignum_neq(a, b)`

a != b.

Returns `bool`

### bignum_lt

`bignum_lt(a, b)`

a < b.

Returns `bool`

### bignum_lte

`bignum_lte(a, b)`

a <= b.

Returns `bool`

### bignum_gt

`bignum_gt(a, b)`

a > b.

Returns `bool`

### bignum_gte

`bignum_gte(a, b)`

a >= b. For "can I afford it": bignum_gte(gold, price).

Returns `bool`

### bignum_eq_tolerance

`bignum_eq_tolerance(a, b, [tolerance])`

Whether a and b differ by at most `tolerance` (1e-9) times the larger of them.

Returns `bool`

### bignum_sign

`bignum_sign(num)`

-1, 0 or 1.

Returns `real`

### bignum_is_zero

`bignum_is_zero(num)`

Whether num is 0.

Returns `bool`

### bignum_max

`bignum_max(a, b, [out])`

The larger of a and b (a copy).

Returns `array`

### bignum_min

`bignum_min(a, b, [out])`

The smaller of a and b (a copy).

Returns `array`

### bignum_clamp

`bignum_clamp(num, low, high, [out])`

num kept between low and high (a copy).

Returns `array`

## Idle-game prices

### bignum_afford_geometric

`bignum_afford_geometric(money, price_start, ratio, owned)`

How many items you can buy when the first costs price_start and each costs `ratio` times the one before (ratio > 1), when you own `owned` already. A whole number.

Returns `real`

### bignum_sum_geometric

`bignum_sum_geometric(count, price_start, ratio, owned)`

What `count` items cost together when the first costs price_start and each costs `ratio` times the one before, when you own `owned` already.

Returns `array`

### bignum_afford_arithmetic

`bignum_afford_arithmetic(money, price_start, price_add, owned)`

How many items you can buy when the first costs price_start and each costs price_add more than the one before, when you own `owned` already. A whole number.

Returns `real`

### bignum_sum_arithmetic

`bignum_sum_arithmetic(count, price_start, price_add, owned)`

What `count` items cost together when the first costs price_start and each costs price_add more than the one before, when you own `owned` already.

Returns `array`

## Text

### bignum_format

`bignum_format(num, [decimals])`

Short idle-game text: 999, 1.23K, 45.60M, 7.89B, 1.00T, then two letters (1.00aa = 1e15, 1.00ab = 1e18 ... zz = 1e2040), then scientific. Below 1000 the number is shown with up to `decimals` (2) decimals and no trailing zeros.

Returns `string`

### bignum_format_sci

`bignum_format_sci(num, [decimals])`

Scientific notation, 1.23e45 (numbers below 1000 as plain numbers).

Returns `string`

### bignum_format_eng

`bignum_format_eng(num, [decimals])`

Engineering notation: the exponent is a multiple of 3, 12.30e45 (numbers below 1000 as plain numbers).

Returns `string`

### bignum_format_words

`bignum_format_words(num, [decimals])`

In words: 1.23 thousand, 4.56 million ... 7.89 centillion (1e303); beyond that scientific.

Returns `string`

### bignum_format_plain

`bignum_format_plain(num, [separator])`

Every digit of a whole number with a separator (","): 1,234,567. Rounded to a whole number. From 1e15 on it gives bignum_format's text.

Returns `string`

### bignum_format_as

`bignum_format_as(num, style, [decimals])`

Text in a style chosen at run time (a player setting): BIGNUM_STYLE_SHORT, BIGNUM_STYLE_SCIENTIFIC, BIGNUM_STYLE_ENGINEERING, BIGNUM_STYLE_WORDS or BIGNUM_STYLE_PLAIN.

Returns `string`

### bignum_suffix

`bignum_suffix(group)`

The short suffix of 1000^group: 1 "K", 2 "M", 3 "B", 4 "T", 5 "aa", 6 "ab" ... 680 "zz"; "" for 0 and beyond.

Returns `string`

### bignum_word

`bignum_word(group)`

The English word for 1000^group: 1 "thousand", 2 "million" ... 101 "centillion"; "" for 0 and beyond.

Returns `string`

# Exact big integers (script GMBigNum_int)

## Making big integers

### bignum_int

`bignum_int([value])`

A big integer from a whole number (a fraction is cut off towards 0), an int64, a string of digits ("-123456789012345678901234567890", also "1.5e30"), a bignum (its whole part) or another big integer. A string that isn't a number gives "0" (bignum_int_from_string tells you instead).

Returns `string` the big integer

### bignum_int_from_string

`bignum_int_from_string(text, [fallback])`

Reads a whole number written in digits, with an optional sign, such as "-1234567890123456789012345" (spaces around it are ignored). "1.5e30" and "12e3" work too; a fraction is cut off.

Returns `string` the big integer, or `fallback` (undefined) when the text isn't a number

### bignum_int_to_string

`bignum_int_to_string(num)`

Every digit, with "-" in front when negative: for showing and for saving. The same as bignum_int(num).

Returns `string`

### bignum_int_format

`bignum_int_format(num, [separator])`

Every digit in groups of three: 1,234,567,890.

Returns `string`

### bignum_int_to_real

`bignum_int_to_real(num)`

The nearest GameMaker number. Beyond about 1.8e308 it is infinity.

Returns `real`

### bignum_int_to_bignum

`bignum_int_to_bignum(num, [out])`

The big integer as a (fast) bignum, with its first 16 or so digits.

Returns `array`

### bignum_int_is

`bignum_int_is(value)`

Whether a value is a big integer: text of a whole number in its plain form ("42", not "042" or 42).

Returns `bool`

### bignum_int_digits

`bignum_int_digits(num)`

How many decimal digits |num| has (1 for 0).

Returns `real`

## Arithmetic

### bignum_int_add

`bignum_int_add(a, b)`

a + b.

Returns `string`

### bignum_int_sub

`bignum_int_sub(a, b)`

a - b.

Returns `string`

### bignum_int_mul

`bignum_int_mul(a, b)`

a * b.

Returns `string`

### bignum_int_divmod

`bignum_int_divmod(a, b)`

[a div b, a mod b], cut towards 0 like GameMaker's div and mod: the remainder has a's sign. Dividing by 0 is an error.

Returns `array` [quotient, remainder]

### bignum_int_div

`bignum_int_div(a, b)`

a div b: the quotient cut towards 0 (7 div 2 = 3, -7 div 2 = -3).

Returns `string`

### bignum_int_mod

`bignum_int_mod(a, b)`

a mod b: the remainder, with a's sign (-7 mod 2 = -1).

Returns `string`

### bignum_int_pow

`bignum_int_pow(num, power)`

num to a whole power of 0 or more (a plain number).

Returns `string`

### bignum_int_neg

`bignum_int_neg(num)`

-num.

Returns `string`

### bignum_int_abs

`bignum_int_abs(num)`

|num|.

Returns `string`

### bignum_int_sqrt

`bignum_int_sqrt(num)`

The whole square root, rounded down. Negative num is an error.

Returns `string`

### bignum_int_gcd

`bignum_int_gcd(a, b)`

The greatest common divisor (0 or more).

Returns `string`

### bignum_int_factorial

`bignum_int_factorial(n)`

n! for a whole number n from 0 to 1000000 (1 * 2 * ... * n).

Returns `string`

## Comparing

### bignum_int_cmp

`bignum_int_cmp(a, b)`

-1 when a < b, 0 when equal, 1 when a > b.

Returns `real`

### bignum_int_eq

`bignum_int_eq(a, b)`

a == b.

Returns `bool`

### bignum_int_lt

`bignum_int_lt(a, b)`

a < b.

Returns `bool`

### bignum_int_lte

`bignum_int_lte(a, b)`

a <= b.

Returns `bool`

### bignum_int_gt

`bignum_int_gt(a, b)`

a > b.

Returns `bool`

### bignum_int_gte

`bignum_int_gte(a, b)`

a >= b.

Returns `bool`

### bignum_int_sign

`bignum_int_sign(num)`

-1, 0 or 1.

Returns `real`

### bignum_int_is_zero

`bignum_int_is_zero(num)`

Whether num is 0.

Returns `bool`

### bignum_int_is_even

`bignum_int_is_even(num)`

Whether num is even.

Returns `bool`

## Native or GML

### bignum_int_is_native

`bignum_int_is_native()`

Whether big integers are worked out by the extension's native code (true) or in GML (false). On HTML5 it turns true a moment after the game starts, once the WebAssembly part has loaded. On Android, where each call into the extension costs about 0.2 ms, numbers of fewer than 250 digits (all inputs together) are still worked out in GML, which is quicker for them.

Returns `bool`

### bignum_int_use_gml

`bignum_int_use_gml(enable)`

true makes every big integer be worked out in GML, even where the native code is there (for tests and comparisons); false goes back to native when it is there. The answers are the same either way.

Returns `undefined`
