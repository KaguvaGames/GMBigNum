# GMBigNum

Numbers far beyond GameMaker's own, for idle and clicker games: gold that grows to 1e300, 1e10000 and up to about
1e9000000000000000, shown as `1.23K`, `4.56aa`, `7.89e1234` or `1.49 septenquadragintillion`. Plus exact whole numbers of any
size, every digit kept, for the things that must not round (counters, IDs, factorials, puzzles). Every function starts with
`bignum_`.

![The demo, 60 seconds in, short style](docs/shot_short.png)

- **Fast bignums** (`bignum_*`): a number is an array `[mantissa, exponent]`, the design of
  [break_infinity.js](https://github.com/Patashu/break_infinity.js), written anew in GML. They do arithmetic, powers, roots,
  logarithms, rounding and comparing, plus the sums idle games need: what 25 more machines cost, and how many you can afford.
  They are pure GML, so they run on every platform.
- **Thousands of updates a frame:** every function can write its answer into an existing bignum, so `bignum_add(gold,
  income, gold)` creates nothing for the garbage collector. 10,000 multiply-and-add updates take 10 to 45 ms on our PC,
  Mac and phones (97 ms on a slow virtual machine), so about 4,000 to 17,000 fit in one 60 fps frame (numbers below).
- **Clear text in five styles:** short suffixes (K, M, B, T, then aa, ab ... zz, then aaa), scientific, engineering, words
  (thousand ... centillion and beyond) and plain digits with separators. `bignum_to_string` and `bignum_from_string` save and
  load a bignum exactly.
- **Exact big integers** (`bignum_int_*`): a big integer is plain decimal text, such as `"-1234567890123456789012345"`. You can
  save it as it is, use it as a map key, or compare it with `==`. You can add, subtract, multiply, divide, take the
  remainder, powers, square roots, the gcd and factorials. They are worked out in C++ (WebAssembly on HTML5), 20 to 270 times
  faster than GML. Where the native part is missing, pure GML gives the same answers.
- **The same results everywhere:** the self-test's checksums of thousands of results are the same on Windows, macOS, Linux,
  HTML5, Android and iOS. GameMaker's comparison epsilon is never in the way: 1.000001 and 1.000002 stay different.

```gml
// Create
gold = bignum(0);
income = bignum(5);
price = bignum(15);

// Step: 60 times a second, no garbage
bignum_add(gold, bignum_mul(income, delta_time / 1000000), gold);
if (bought && bignum_gte(gold, price)) {
    bignum_sub(gold, price, gold);
    bignum_mul(price, 1.15, price);       // each costs 15% more
    bignum_mul(income, 1.1, income);
}

// Draw GUI
draw_text(20, 20, bignum_format(gold) + " gold");            // 4.56aa gold
draw_text(20, 40, bignum_format_words(gold));                 // 4.56 octillion

// Save and load
ini_write_string("game", "gold", bignum_to_string(gold));     // "4.56e27"
gold = bignum_from_string(ini_read_string("game", "gold", "0"), bignum(0));

// How many machines can I buy (base price 15, each 15% more, 40 owned already)?
var n = bignum_afford_geometric(gold, 15, 1.15, 40);

// Exact whole numbers
var f = bignum_int_factorial(100);                            // "93326215443944152681699238856266700490715968264381621468..."
var q = bignum_int_div(f, bignum_int_pow(2, 90));
show_debug_message(bignum_int_format(q));                     // with a comma every three digits
```

All 87 functions: [docs/API.md](docs/API.md).

## When to use it

**A good choice for:**

- Idle and clicker games whose numbers grow past what GameMaker can hold, shown as 1.23K or 4.56aa.
- Working out what 25 more machines cost, or how many the player can afford, in one call.
- Exact whole numbers of any length, 20 to 270 times faster than the same work in GML.

**Better with something else:**

- Games whose numbers stay under about 1e300: GameMaker's normal numbers are much faster and need no extension.
- Whole numbers up to 64 bits that must be exact: GameMaker's int64 is built in.
- Changing tens of thousands of big numbers every frame: 10,000 updates took 10 to 45 ms on our PC, Mac and phones.

## Install

Copy into your project, from `source/GMBigNum_gml`:

- the scripts `GMBigNum_fast` (fast bignums) and `GMBigNum_int` (exact integers; it needs `GMBigNum_fast`);
- for the native exact integers, also the extension `GMBigNum` with the extension `ExtensionCore` and the scripts
  `ExtensionCore_api`, `ExtensionCore_exports` and `GMBigNum_API`. Without them `bignum_int_*` works the same in GML, only
  slower.

Or import the whole `GMBigNum` and `ExtensionCore` folders of the demo project with GameMaker's Local Package import.

## The demo

Open `source/GMBigNum_gml/GMBigNum.yyp` and run it. It is a small idle game with eight machines, each of which makes the
one below it. Gold races past 1e100 in about 40 seconds and past 1e300 in about five minutes. The buttons change the text style,
turn the auto-buyer on and off, warp time by 10 or 100, add 10% gold, and start a stress test with 10,000 bignums updated
every frame. The bottom line shows an exact factorial as a big integer. The keys are S, A and space.

| Words style | Scientific style, warp x100, stress test on |
|---|---|
| ![Words style](docs/shot_words.png) | ![Scientific style](docs/shot_sci.png) |

## Tested

The self-test checks:

- making, reading and saving numbers (1,000 random round trips);
- 900 random sums, products and quotients against slow exact ones;
- powers, logarithms and rounding;
- comparisons near GameMaker's epsilon;
- every text style;
- the idle-game sums;
- big integers: fixed cases, plus 150 random pairs up to 900 digits (`a * b / b = a`, `q * b + r = a`, Karatsuba against
  schoolbook). They run once in native code and once in GML, and both must give the same text;
- the demo played by its bot for two minutes.

Eleven checksums of the results must be the same on every platform. All gave `eaf89a082af02094`, on the two real phones too.

| Platform | Passed | Failed | Big integers |
|---|---|---|---|
| Windows 10 (desktop PC) | 2837 | 0 | native (DLL) |
| macOS (Mac mini, Apple silicon) | 2837 | 0 | native (dylib, arm64 + x86_64) |
| Linux (Ubuntu, virtual machine) | 2837 | 0 | native (.so, glibc 2.34) |
| HTML5 (Edge, headless) | 2837 | 0 | native (WebAssembly, 18 KB gzipped) |
| Android (emulator, arm64) | 2837 | 0 | native (.so), GML below 250 digits |
| iOS (simulator) | 2837 | 0 | native (xcframework) |
| **Pixel 9** (real phone) | 2837 | 0 | native (.so), GML below 250 digits |
| **iPhone 13** (real phone) | 2837 | 0 | native (xcframework) |

All are VM builds of GameMaker 2024.14.4.268. The native core was also checked against Python's integers on 5,018 random and
edge cases (`tests/core`).

**Never tried:** tablets, other phones, YYC builds, Firefox and Safari, consoles.

### Speed of fast bignums

Nanoseconds for one call (VM builds). `out` means the answer was written into an existing bignum.

| | add (out) | mul (out) | compare | format | 10,000 updates* |
|---|---|---|---|---|---|
| Windows 10 (desktop PC) | 2197 | 2098 | 1142 | 15445 | 44.7 ms |
| macOS (Mac mini) | 990 | 756 | 491 | 6008 | 16.9 ms |
| HTML5 (Edge on a laptop) | 536 | 445 | 193 | 1721 | 9.8 ms |
| Android (emulator) | 2982 | 1457 | 1160 | 13152 | 29.9 ms |
| Pixel 9 | 1107 | 891 | 602 | 9557 | 19.1 ms |
| iPhone 13 | 861 | 649 | 435 | 5502 | 14.9 ms |
| Linux (virtual machine) | 5123 | 3967 | 2841 | 34554 | 96.6 ms |

\* `bignum_mul(n, 1.0001, n); bignum_add(n, inc, n);` for 10,000 different bignums.

A bignum call costs about as much as five to ten GML function calls. Most of that time goes to GameMaker's comparisons
and array reads, and the call to the function itself. Format numbers for the screen only when they change, or a few times
a second.

### Exact integers: native or GML

Microseconds for one call on the Windows PC (from GML, with the text going in and out):

| digits | add native / GML | multiply native / GML | divide (2n by n) native / GML |
|---|---|---|---|
| 10 | 4.2 / 54 | 3.3 / 69 | 3.7 / 85 |
| 100 | 5.3 / 244 | 6.3 / 368 | 8.4 / 575 |
| 1,000 | 26 / 3,195 | 90 / 10,074 | 81 / 27,134 |
| 10,000 | 147 / 154,122 | 1,905 / 515,383 | 5,024 / 1,968,442 |

1000! takes 0.28 ms native and 100 ms in GML; 2^10000 takes 0.19 ms and 27 ms. These measurements decided the design.
At first the big integers were pure GML structs of 7-digit groups (schoolbook, Karatsuba and Knuth's long division). They
were correct, but 20 to 400 times slower than the same work in C++. Even with the text passed in and out on every call,
native is far ahead. So the work is done by a small C++ core of our own (base 10^9, Karatsuba, Knuth's algorithm D), and the
GML version stays as the fallback and as a check in the self-test.

On Android each call into an extension goes through Java and costs about 0.15 to 0.2 ms (Pixel 9: 150 µs even for 10 digits). There, numbers with fewer than 250 digits
(all inputs together) are worked out in GML, which is quicker for them. The answers are the same either way.

## Building the native part

The extension is made with YoYo Games' extgen (the API is in `source/GMBigNum_gml/extensions/GMBigNum/source/spec.gmidl`).
The C++ is in `src/core/bn_int.cpp` (the numbers) and `src/native/GMBigNum_native.cpp` (the functions GML calls). The
scripts in `tools/` build each platform: `windows/build_dll.ps1`, `linux/build_so.sh`, `windows/android_ndk.sh`,
`web/build_wasm.sh` (Emscripten), and on a Mac CMake's `macos-release` preset and `mac/run_ios_sim.sh` (xcframework). The
compiled libraries are in the repository, so you don't need to build anything to use it.

## How it compares

Checked on 25 December 2026.

- **GameMaker itself** has no numbers beyond 64-bit doubles and int64, and YoYo Games publishes no big-number extension.
- **[break_infinity.js](https://github.com/Patashu/break_infinity.js)** (JavaScript, MIT) is the library whose design the
  fast bignums follow. GMBigNum is a new implementation in GML; no code was copied.
- **[JujuAdams/BIG](https://github.com/JujuAdams/BIG)** has fixed-width big integers in GML. **BigNum.gml** (itch.io, 2020)
  and the old Marketplace assets "Big Numbers" and "Large Numbers" (around 2016) are older GML attempts. None of them has
  break_infinity-style numbers for idle games. We didn't test them, so we don't compare features or speed.

## Support

GMBigNum is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

Free for any purpose, also in games you sell, with one line in the credits: "Uses GMBigNum by Kaguva Games". See
[LICENSE](LICENSE).

GMBigNum isn't made or endorsed by the authors of break_infinity.js or by YoYo Games. Other people's work inside it (on
HTML5 only: parts of Emscripten's C and C++ libraries) is listed in [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt).
