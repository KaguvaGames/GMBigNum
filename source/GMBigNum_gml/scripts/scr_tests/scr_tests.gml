// The self-test of GMBigNum. It runs with GMBIGNUM_AUTOTEST=1, the argument -autotest, ?autotest=1 in a browser, or the
// word autotest in an included file demo_switches.txt. The log (gmbignum_log.txt) ends with RESULT=PASS or RESULT=FAIL;
// in a browser it is sent to the test server. "SUM" lines are checksums that must be the same on every platform.

function test_web() {
    return os_browser != browser_not_a_browser;
}

function test_log(line) {
    array_push(global.test.lines, line);
    show_debug_message("[gmbn] " + line);
    if (test_web()) return;
    var f = file_text_open_append("gmbignum_log.txt");  // at once: a crash must not take the log with it
    file_text_write_string(f, line);
    file_text_writeln(f);
    file_text_close(f);
}

function test_ok(good, what) {
    if (good) {
        global.test.pass++;
        return true;
    }
    global.test.fail++;
    if (global.test.fail <= 80) test_log("FAIL " + global.test.title + ": " + what);
    return false;
}

function test_same(a, b, what) {
    return test_ok(typeof(a) == typeof(b) && a == b, what + ": " + string(a) + " (" + typeof(a) + "), expected " + string(b) + " (" + typeof(b) + ")");
}

/// Two hashes of the bytes of a text, as 16 hex digits. Only + * mod on whole numbers below 2^53: the same everywhere.
function test_hash(text) {
    var n = string_byte_length(text), b = buffer_create(n + 1, buffer_fixed, 1), h1 = 5381, h2 = 7, i, c;
    buffer_write(b, buffer_text, text);
    for (i = 0; i < n; i++) {
        c = buffer_peek(b, i, buffer_u8);
        h1 = (h1 * 33 + c) mod 4294967296;
        h2 = (h2 * 131 + c + 1) mod 2147483647;
    }
    buffer_delete(b);
    return test_hex(h1, 8) + test_hex(h2, 8);
}

function test_hex(v, digits) {
    var s = "";
    repeat (digits) {
        s = string_char_at("0123456789abcdef", (v mod 16) + 1) + s;
        v = floor(v / 16);
    }
    return s;
}

/// Writes a checksum line: the same text must give the same line on every platform.
function test_sum(name, text) {
    var h = test_hash(text);
    array_push(global.test.sums, name + " " + h);
    test_log("SUM " + name + " " + h + " (" + string(string_length(text)) + " chars)");
    test_save_text("gmbignum_sum_" + name + ".txt", text);
}

function test_save_text(file, text) {
    if (test_web()) {
        http_request("/save?name=" + file, "POST", ds_map_create(), text);
        return;
    }
    var b = buffer_create(string_byte_length(text) + 1, buffer_grow, 1);
    buffer_write(b, buffer_text, text);
    buffer_save(b, file);
    buffer_delete(b);
}

/// A whole number from 0 to n - 1 (Park and Miller). One call per statement: argument order differs on HTML5.
function test_rand(o, n) {
    o.rng = (o.rng * 16807) mod 2147483647;
    return o.rng mod n;
}

/// A random bignum: a mantissa with all its bits, an exponent from -e to e, sometimes negative.
function test_rand_big(o, e) {
    var a = test_rand(o, 2147483646);
    var b = test_rand(o, 2147483646);
    var m = 1 + (a + b / 2147483647) / 2147483647 * 9;
    if (m >= 10) m = 9.75;
    var ex = test_rand(o, 2 * e + 1) - e;
    var neg = test_rand(o, 4) == 0;
    return bignum_make(neg ? -m : m, ex);
}

/// A random big integer of `limbs` groups of seven digits.
function test_rand_int(o, limbs, top = -1) {
    var d = array_create(limbs), i;
    for (i = 0; i < limbs; i++) d[i] = test_rand(o, 10000000);
    if (d[limbs - 1] == 0) d[limbs - 1] = 1;
    if (top >= 1) d[limbs - 1] = top;
    var neg = test_rand(o, 3) == 0;
    return __bignum_intg_to_string({ s: neg ? -1 : 1, d: d });
}

/// |a - b| < tolerance, with no epsilon in the way.
function test_near(a, b, tolerance) {
    return abs(a - b) / tolerance < 1;
}

/// m * 10^k as a GameMaker number (GML has no 1e300 literals).
function test_e(m, k) {
    return m * global.__bignum_p10[k + 400];
}

// ---- the queue ------------------------------------------------------------------------------------------------------

function test_begin() {
    global.test = { lines: [], sums: [], pass: 0, fail: 0, jobs: [], done: false, quit_in: 30, title: "", t0: get_timer(), speed: [] };
    if (!test_web() && file_exists("gmbignum_log.txt")) file_delete("gmbignum_log.txt");
    test_log("GMBigNum " + BIGNUM_VERSION + ", GameMaker " + GM_runtime_version + (test_web() ? ", browser" : ", os " + string(os_type)) + (code_is_compiled() ? ", compiled" : ""));
    test_add("GML facts", test_facts);
    test_add("making and reading", test_making);
    test_add("arithmetic", test_arithmetic);
    test_add("powers and logarithms", test_powers);
    test_add("rounding", test_rounding);
    test_add("comparing", test_comparing);
    test_add("text", test_text);
    test_add("saving", test_saving);
    test_add("idle prices", test_idle);
    test_add("integers", test_integers);
    test_add("random integers", test_random_integers);
    test_add("demo", test_demo_run);
    test_add("speed", test_speed);
    test_add("speed of integers", test_speed_int);
    test_add("speed of GML itself", test_basics);
}

function test_add(name, f) {
    array_push(global.test.jobs, { title: name, f: f });
}

/// One job a frame.
function test_step() {
    var T = global.test;
    if (T.done) {
        T.quit_in--;
        if (T.quit_in == 0 && !test_web()) game_end();
        return;
    }
    if (array_length(T.jobs) == 0) {
        test_finish();
        return;
    }
    var job = T.jobs[0];
    array_delete(T.jobs, 0, 1);
    T.title = job.title;
    var p0 = T.pass, f0 = T.fail, t0 = get_timer();
    job.f();
    test_log(job.title + ": " + string(T.pass - p0) + " passed, " + string(T.fail - f0) + " failed, " + string(round((get_timer() - t0) / 1000)) + " ms");
}

function test_finish() {
    var T = global.test, alltext = "";
    for (var i = 0; i < array_length(T.sums); i++) alltext += T.sums[i] + "\n";
    test_log("HASH " + test_hash(alltext) + " of " + string(array_length(T.sums)) + " checksums");
    for (i = 0; i < array_length(T.speed); i++) test_log(T.speed[i]);
    test_log("RESULT=" + (T.fail == 0 ? "PASS" : "FAIL") + " passed " + string(T.pass) + " failed " + string(T.fail) + " in " + string(round((get_timer() - T.t0) / 1000000)) + " s");
    if (test_web()) {
        var text = "";
        for (i = 0; i < array_length(T.lines); i++) text += T.lines[i] + "\n";
        test_save_text("gmbignum_log.txt", text);
    }
    T.done = true;
}

function test_speed_line(line) {
    array_push(global.test.speed, line);
    test_log(line);
}

// ---- the tests ------------------------------------------------------------------------------------------------------

/// What GameMaker itself does with numbers here (logged, not checked: the reason for GMBigNum's care).
function test_facts() {
    var tiny = 0.0000001, a = 1.000001, b = 1.000002, w = 1234567, big = test_e(1, 15);
    test_log("facts: 1e-7 == 0 is " + string(tiny == 0) + "; 1.000001 < 1.000002 is " + string(a < b) + "; epsilon " + string(math_get_epsilon())
        + "; string(1234567) = " + string(w) + "; string(1e15) = " + string(big) + "; real(\"1e5\") = " + string(real("1e5"))
        + "; sign(1e-7) = " + string(sign(tiny)) + "; round(0.5) = " + string(round(0.5)) + "; round(2.5) = " + string(round(2.5))
        + "; -7 mod 2 = " + string(-7 mod 2) + "; string_format(1/3, 1, 16) = " + string_format(1 / 3, 1, 16));
    // what GMBigNum relies on
    test_same(string(w), "1234567", "string() of a whole number");
    test_same(string(10234567), "10234567", "string() of an eight-digit whole number");
    test_same(-7 mod 2, -1, "mod keeps the dividend's sign");
    test_same(9007199254740991.0 mod 10000000, 4740991, "mod of a big whole number is exact");
    test_same(global.__bignum_p10[400 + 22], test_e(1, 22), "1e22 in the table");
    test_ok(global.__bignum_p10[400 - 1] * 10 == 1, "1e-1 in the table");
}

function test_making() {
    var text = "", list, i, r;
    test_same(bignum_to_string(bignum()), "0", "no value");
    test_same(bignum_to_string(bignum(0.0000001)), "1e-7", "1e-7 is not 0 (GameMaker's == would say it is)");
    test_same(bignum_exponent(test_e(5, -320)), -320, "a subnormal number keeps its exponent");
    test_same(bignum_to_string(bignum(-250)), "-2.5e2", "-250");
    test_same(bignum_to_string(bignum_make(250, 3)), "2.5e5", "bignum_make normalises");
    test_same(bignum_to_string(bignum(int64(123456789))), "1.23456789e8", "int64");
    test_same(bignum_to_string(bignum(true)), "1", "true");
    test_same(bignum_to_string(bignum(infinity)), "9.999999999999998e9000000000000000", "infinity saturates");
    test_same(bignum_to_string(bignum(NaN)), "0", "NaN gives 0");
    var a = bignum(5), c = bignum(a);
    bignum_add(a, 1, a);
    test_same(bignum_to_string(c), "5", "bignum(x) copies");
    test_ok(bignum_is(a) && !bignum_is([1, 2, 3]) && !bignum_is(5), "bignum_is");
    // strings
    list = ["123", " -2.5E-3 ", "+7", ".5", "5.", "-.25", "000123.4500", "1e9000000000000000", "-1e-9000000000000000", "1e9000000000000001",
        "1e-9000000000000001", "inf", "-Infinity", "0", "-0.000", "100000000000000000000000000000000000000000000000000",
        "123456789012345678901234567890123456789012345678901234567890e-30", "0.000000000000000000000000000000000000000000000000000000012345",
        "1.7976931348623157e308", "1e400", "9.99999999999999999999", "4.9e-324"];
    for (i = 0; i < array_length(list); i++) {
        r = bignum_from_string(list[i]);
        text += list[i] + " -> " + (is_undefined(r) ? "undefined" : bignum_to_string(r)) + "\n";
    }
    test_same(bignum_to_string(bignum_from_string("1e400")), "1e400", "beyond doubles");
    test_same(bignum_to_string(bignum_from_string(".5")), "5e-1", ".5");
    test_same(bignum_to_string(bignum_from_string("-.25")), "-2.5e-1", "-.25");
    test_same(bignum_to_string(bignum_from_string("1e9000000000000001")), "9.999999999999998e9000000000000000", "past the limit saturates");
    test_same(bignum_to_string(bignum_from_string("1e-9000000000000001")), "0", "below the limit is 0");
    test_same(bignum_to_string(bignum_from_string("100000000000000000000000000000000000000000000000000")), "1e50", "a long run of digits");
    var bad = ["abc", "1e", "", "  ", "1.2.3", "--1", "1e5.5", "e5", "1,000", "0x10", ".", "-"];
    for (i = 0; i < array_length(bad); i++) {
        test_ok(is_undefined(bignum_from_string(bad[i])), "\"" + bad[i] + "\" is not a number");
        test_same(bignum_to_string(bignum(bad[i])), "0", "bignum(\"" + bad[i] + "\")");
    }
    test_same(bignum_to_real(bignum("1.5e300")), test_e(1.5, 300), "to_real");
    test_same(bignum_to_real(bignum("1e400")), infinity, "to_real overflows to infinity");
    test_same(bignum_to_real(bignum("1e-330")), 0, "to_real underflows to 0");
    test_ok(bignum_to_real(bignum("2.5e-310")) * test_e(1, 300) * test_e(1, 20) > 1, "to_real of a subnormal");
    test_sum("making", text);
}

function test_arithmetic() {
    var o = { rng: 12345 }, text = "", i, a, b, k;
    test_same(bignum_to_string(bignum_add(test_e(1, 300), test_e(1, 300))), "2e300", "1e300 + 1e300");
    test_same(bignum_to_string(bignum_sub(test_e(1, 300), test_e(1, 300))), "0", "1e300 - 1e300");
    test_same(bignum_to_string(bignum_add(test_e(1, 20), 1)), "1e20", "1e20 + 1: 1 is too small to count");
    test_same(bignum_to_string(bignum_add(bignum("1e5000"), bignum("-1e4999"))), "9e4999", "1e5000 - 1e4999");
    test_same(bignum_to_string(bignum_mul(200000.0, 500000.0)), "1e11", "2e5 * 5e5");
    test_same(bignum_to_string(bignum_mul(bignum("1e9000000000000"), bignum("1e9000000000000"))), "1e18000000000000", "huge times huge");
    test_same(bignum_to_string(bignum_div(1, 0)), "9.999999999999998e9000000000000000", "1 / 0");
    test_same(bignum_to_string(bignum_div(0, 0)), "0", "0 / 0");
    test_same(bignum_to_string(bignum_div(-6, 3)), "-2", "-6 / 3");
    test_same(bignum_to_string(bignum_mul(bignum("2e10"), 0.5)), "1e10", "times a plain number");
    test_same(bignum_to_string(bignum_mul(bignum("2e10"), 0)), "0", "times 0");
    test_same(bignum_to_string(bignum_recip(bignum("4e10"))), "2.5e-11", "1 / 4e10");
    test_same(bignum_to_string(bignum_neg(bignum("4e10"))), "-4e10", "neg");
    test_same(bignum_to_string(bignum_abs(bignum("-4e10"))), "4e10", "abs");
    test_same(bignum_to_string(bignum_sqr(bignum("3e100"))), "9e200", "sqr");
    test_same(bignum_to_string(bignum_mul(bignum("9e9000000000000000"), 10)), "9.999999999999998e9000000000000000", "saturates");
    test_same(bignum_to_string(bignum_div(bignum("1e-9000000000000000"), 10)), "0", "underflows to 0");
    // in place, and out = an input
    a = bignum(100);
    b = a;
    bignum_add(a, 50, a);
    test_same(bignum_to_string(b), "1.5e2", "in place adds into the same array");
    var out = bignum(0);
    test_ok(bignum_mul(a, a, out) == out, "out is returned");
    test_same(bignum_to_string(out), "2.25e4", "out holds the answer");
    // random pairs, every digit: + - * / are exact IEEE operations, the same on every platform
    for (i = 0; i < 600; i++) {
        k = (i < 200) ? 20 : ((i < 400) ? 400 : 4000000000000.0);
        a = test_rand_big(o, k);
        b = test_rand_big(o, k);
        text += bignum_to_string(bignum_add(a, b)) + " " + bignum_to_string(bignum_sub(a, b)) + " " + bignum_to_string(bignum_mul(a, b)) + " " + bignum_to_string(bignum_div(a, b)) + "\n";
        // a + b - b is a within rounding, a * b / b too
        if (!test_ok(bignum_eq_tolerance(bignum_div(bignum_mul(a, b), b), a, 0.00000000000001), "a * b / b = a for " + bignum_to_string(a) + ", " + bignum_to_string(b))) break;
        if (bignum_exponent(a) - bignum_exponent(b) > 3) test_ok(bignum_eq_tolerance(bignum_sub(bignum_add(a, b), b), a, 0.000000001), "a + b - b = a");
    }
    // adding up 1 a million times, as an idle game adds income
    var sum = bignum(0);
    for (i = 0; i < 100000; i++) bignum_add(sum, 1, sum);
    test_same(bignum_to_string(sum), "1e5", "100000 times + 1");
    sum = bignum(0);
    for (i = 0; i < 1000; i++) bignum_add(sum, 0.1, sum);
    test_ok(bignum_eq_tolerance(sum, 100, 0.000000000001), "1000 times + 0.1");
    text += bignum_to_string(sum) + "\n";
    test_sum("arithmetic", text);
}

function test_powers() {
    var o = { rng: 777 }, text = "", i, a, p;
    test_same(bignum_to_string(bignum_pow(2, 10)), "1.024e3", "2^10");
    test_same(bignum_to_string(bignum_pow(10, 1000000000000.0)), "1e1000000000000", "10^1e12");
    test_same(bignum_exponent(bignum_pow(10, test_e(1, 16))), BIGNUM_EXP_LIMIT, "10^1e16 saturates");
    test_same(bignum_to_string(bignum_pow(-2, 3)), "-8", "(-2)^3");
    test_same(bignum_to_string(bignum_pow(-2, 4)), "1.6e1", "(-2)^4");
    test_same(bignum_to_string(bignum_pow(-2, 0.5)), "0", "(-2)^0.5 has no answer: 0");
    test_same(bignum_to_string(bignum_pow(0, 0)), "1", "0^0");
    test_same(bignum_to_string(bignum_pow(0, 3)), "0", "0^3");
    test_same(bignum_to_string(bignum_pow(2, -2)), "2.5e-1", "2^-2");
    test_ok(bignum_eq_tolerance(bignum_pow(2, 1024), bignum("1.7976931348623159e308"), 0.00000000000001), "2^1024 past doubles");
    test_same(bignum_to_string(bignum_sqrt(bignum("4e300"))), "2e150", "sqrt 4e300");
    test_same(bignum_to_string(bignum_sqrt(bignum("1e301"))), bignum_to_string(bignum_make(sqrt(10), 150)), "sqrt 1e301");
    test_same(bignum_to_string(bignum_sqrt(-4)), "0", "sqrt of a negative number");
    test_ok(bignum_eq_tolerance(bignum_cbrt(bignum("-8e300")), bignum("-2e100"), 0.00000000000001), "cbrt -8e300");
    test_ok(bignum_eq_tolerance(bignum_cbrt(bignum("2.7e301")), bignum("3e100"), 0.00000000000001), "cbrt 2.7e301");
    test_ok(bignum_eq_tolerance(bignum_root(bignum("1e300"), 3), bignum("1e100"), 0.000000000001), "3rd root of 1e300");
    test_ok(bignum_eq_tolerance(bignum_exp(1), 2.718281828459045, 0.00000000000001), "e^1");
    test_ok(bignum_eq_tolerance(bignum_exp(1000), bignum("1.9700711140170469e434"), 0.000000000001), "e^1000");
    test_ok(bignum_eq_tolerance(bignum_pow10(2.5), 316.22776601683796, 0.00000000000001), "10^2.5");
    test_ok(test_near(bignum_log10(bignum("3e1000")), 1000.4771212547197, 0.000000001), "log10 3e1000");
    test_ok(test_near(bignum_ln(bignum("1e100")), 230.25850929940458, 0.000000001), "ln 1e100");
    test_ok(test_near(bignum_log2(1024), 10, 0.000000000001), "log2 1024");
    test_ok(test_near(bignum_log(bignum("1e300"), 1000), 100, 0.000000001), "log base 1000");
    test_same(bignum_log10(0), -infinity, "log10 0");
    test_ok(is_nan(bignum_log10(-5)), "log10 of a negative number");
    // power(), log10() and exp() may differ in the last bit between C and JavaScript: 10 digits are compared
    for (i = 0; i < 200; i++) {
        a = test_rand_big(o, 300);
        bignum_abs(a, a);
        p = test_rand(o, 2000) / 100 - 10;
        text += bignum_format_sci(bignum_pow(a, p), 9) + " " + bignum_format_sci(bignum_pow(a, floor(p)), 9) + " " + bignum_format_sci(bignum_sqrt(a), 9)
            + " " + bignum_format_sci(bignum_cbrt(a), 9) + " " + bignum_format_sci(bignum_pow10(p * 37.3), 9) + " " + bignum_format_sci(bignum_exp(p * 50), 9)
            + " " + bignum_format_sci(bignum(bignum_log10(a)), 9) + "\n";
    }
    test_sum("powers", text);
}

function test_rounding() {
    var vals = [2.5, -2.5, 2.1, -2.1, 2.7, -2.7, 0.4, -0.4, 123, 0.0000001, -0.0000001, test_e(1, 16) + 2, test_e(1.5, 20), 0.999999, 12345.5, -12345.5], text = "", i, v;
    for (i = 0; i < array_length(vals); i++) {
        v = bignum(vals[i]);
        text += string(i) + ": " + bignum_to_string(bignum_floor(v)) + " " + bignum_to_string(bignum_ceil(v)) + " " + bignum_to_string(bignum_round(v)) + " " + bignum_to_string(bignum_trunc(v)) + "\n";
    }
    test_same(bignum_to_string(bignum_floor(2.5)), "2", "floor 2.5");
    test_same(bignum_to_string(bignum_floor(-2.5)), "-3", "floor -2.5");
    test_same(bignum_to_string(bignum_ceil(2.1)), "3", "ceil 2.1");
    test_same(bignum_to_string(bignum_round(2.5)), "3", "round 2.5 (halves go up)");
    test_same(bignum_to_string(bignum_round(-2.5)), "-2", "round -2.5");
    test_same(bignum_to_string(bignum_trunc(-2.7)), "-2", "trunc -2.7");
    test_same(bignum_to_string(bignum_trunc(-0.0000001)), "0", "trunc -1e-7");
    test_same(bignum_to_string(bignum_floor(123)), "1.23e2", "floor 123 stays 123");
    test_same(bignum_to_string(bignum_floor(bignum_mul(bignum(1.23), 100))), "1.23e2", "floor of 1.23 * 100");
    test_same(bignum_to_string(bignum_floor(bignum("1.5e300"))), "1.5e300", "floor of a huge number");
    test_same(bignum_to_string(bignum_ceil(0.0000001)), "1", "ceil 1e-7");
    test_sum("rounding", text);
}

function test_comparing() {
    var text = "", o = { rng: 99 }, i, a, b;
    test_same(bignum_cmp(1.000001, 1.000002), -1, "1.000001 < 1.000002 (GameMaker's < says no)");
    test_same(bignum_cmp(bignum("1.0000000000000002"), 1), 1, "one bit apart");
    test_same(bignum_cmp(-5, 3), -1, "-5 < 3");
    test_same(bignum_cmp(0, -test_e(1, -300)), 1, "0 > -1e-300");
    test_same(bignum_cmp(0.0000001, 0), 1, "1e-7 > 0");
    test_same(bignum_cmp(bignum("-1e400"), bignum("-1e300")), -1, "-1e400 < -1e300");
    test_same(bignum_cmp(bignum("1e400"), bignum("9e399")), 1, "1e400 > 9e399");
    test_same(bignum_cmp(bignum("7e7"), 70000000), 0, "7e7 = 70000000");
    test_ok(bignum_eq(0, 0) && bignum_neq(1, 2) && bignum_lt(1, 2) && bignum_lte(2, 2) && bignum_gt(3, 2) && bignum_gte(2, 2), "the comparisons");
    test_ok(bignum_eq_tolerance(1, 1 + 0.0000000001) && !bignum_eq_tolerance(1, 1.001), "eq_tolerance");
    test_same(bignum_sign(bignum("-3e500")), -1, "sign");
    test_ok(bignum_is_zero(0) && !bignum_is_zero(test_e(1, -300)), "is_zero");
    test_same(bignum_to_string(bignum_max(bignum("1e500"), 7)), "1e500", "max");
    test_same(bignum_to_string(bignum_min(bignum("1e500"), 7)), "7", "min");
    test_same(bignum_to_string(bignum_clamp(bignum("1e500"), 1, 100)), "1e2", "clamp");
    for (i = 0; i < 300; i++) {
        a = test_rand_big(o, 3);
        b = (i mod 3 == 0) ? bignum_mul(a, 1.0000000001) : test_rand_big(o, 3);
        text += string(bignum_cmp(a, b) + 1);
    }
    test_sum("comparing", text);
}

function test_text() {
    var cases = [
        // value, style, decimals, expected
        [0, 0, 2, "0"], [5, 0, 2, "5"], [12.5, 0, 2, "12.5"], [0.25, 0, 2, "0.25"], [999.994, 0, 2, "999.99"], [999.995, 0, 2, "1.00K"],
        [1234, 0, 2, "1.23K"], [-1234, 0, 2, "-1.23K"], [45600000, 0, 2, "45.60M"], [7890000000.0, 0, 2, "7.89B"], [1000000000000.0, 0, 2, "1.00T"],
        [test_e(1, 15), 0, 2, "1.00aa"], [test_e(1, 18), 0, 2, "1.00ab"], [test_e(1, 93), 0, 2, "1.00ba"], [999999, 0, 2, "1.00M"], ["1e2040", 0, 2, "1.00zz"],
        ["1e2043", 0, 2, "1.00e2043"], [0.001, 0, 2, "1.00e-3"], [0.004, 0, 2, "4.00e-3"], [1234, 0, 0, "1K"], [1234, 0, 3, "1.234K"],
        [123456, 1, 2, "1.23e5"], [999900, 1, 2, "1.00e6"], ["-4.56e123456789", 1, 3, "-4.560e123456789"], ["1e9000000000000000", 1, 1, "1.0e9000000000000000"],
        [123456, 2, 2, "123.46e3"], [100000, 2, 2, "100.00e3"], [999999, 2, 2, "1.00e6"], ["2.5e-8", 2, 2, "2.50e-8"],
        [1500000.0, 3, 2, "1.50 million"], [1234, 3, 1, "1.2 thousand"], [test_e(1, 33), 3, 2, "1.00 decillion"], [test_e(1, 36), 3, 2, "1.00 undecillion"],
        [test_e(1, 48), 3, 2, "1.00 quindecillion"], [test_e(1, 63), 3, 2, "1.00 vigintillion"], [test_e(4.2, 66), 3, 2, "4.20 unvigintillion"], [test_e(1, 303), 3, 2, "1.00 centillion"],
        ["1e306", 3, 2, "1.00e306"], [1234567.4, 4, 2, "1,234,567"], [-1000, 4, 2, "-1,000"], [999, 4, 2, "999"], [test_e(1, 15), 4, 2, "1.00aa"]
    ];
    var text = "", i, c, s, st, d;
    for (i = 0; i < array_length(cases); i++) {
        c = cases[i];
        s = bignum_format_as(bignum(c[0]), c[1], c[2]);
        test_same(s, c[3], "format " + string(c[0]) + " style " + string(c[1]));
    }
    test_same(bignum_format(1234), "1.23K", "bignum_format");
    test_same(bignum_format_sci(1234), "1.23e3", "bignum_format_sci");
    test_same(bignum_format_eng(1234), "1.23e3", "bignum_format_eng");
    test_same(bignum_format_words(1234), "1.23 thousand", "bignum_format_words");
    test_same(bignum_format_plain(1234567, " "), "1 234 567", "bignum_format_plain with a space");
    test_same(bignum_suffix(5) + bignum_suffix(30) + bignum_suffix(680) + bignum_suffix(681), "aaazzz", "suffixes");
    test_same(bignum_word(2) + " " + bignum_word(11) + " " + bignum_word(101) + bignum_word(102), "million decillion centillion", "words");
    // a sweep of every style
    var v = bignum(1);
    for (i = 0; i < 400; i++) {
        for (st = 0; st < 5; st++) for (d = 0; d < 4; d++) text += bignum_format_as(v, st, d) + "|";
        text += "\n";
        bignum_mul(v, 7.77, v);
    }
    test_sum("text", text);
}

function test_saving() {
    var o = { rng: 4242 }, text = "", i, a, s, b, exact = 0;
    for (i = 0; i < 1000; i++) {
        a = test_rand_big(o, (i < 500) ? 400 : test_e(8, 15));
        s = bignum_to_string(a);
        b = bignum_from_string(s);
        // exactly the same bits
        if (bignum_mantissa(a) - bignum_mantissa(b) == 0 && (bignum_mantissa(a) - bignum_mantissa(b)) * test_e(1, 20) == 0 && bignum_exponent(a) == bignum_exponent(b)) exact++;
        else test_ok(false, "round trip of " + s + " gave " + bignum_to_string(b));
        if (i < 100) text += s + "\n";
    }
    test_same(exact, 1000, "1000 bignums saved and read back exactly");
    test_sum("saving", text);
}

function test_idle() {
    var text = "", i;
    test_same(bignum_to_string(bignum_sum_geometric(3, 10, 2, 0)), "7e1", "10 + 20 + 40");
    test_same(bignum_afford_geometric(70, 10, 2, 0), 3, "70 buys 3");
    test_same(bignum_afford_geometric(69, 10, 2, 0), 2, "69 buys 2");
    test_same(bignum_to_string(bignum_sum_geometric(1, 10, 2, 2)), "4e1", "the third costs 40");
    test_same(bignum_afford_geometric(5, 10, 2, 0), 0, "too poor");
    test_same(bignum_to_string(bignum_sum_arithmetic(3, 10, 5, 0)), "4.5e1", "10 + 15 + 20");
    test_same(bignum_afford_arithmetic(45, 10, 5, 0), 3, "45 buys 3");
    test_same(bignum_afford_arithmetic(44, 10, 5, 0), 2, "44 buys 2");
    test_same(bignum_afford_arithmetic(9, 10, 5, 0), 0, "too poor (arithmetic)");
    for (i = 1; i < 60; i++) {
        var money = bignum_pow10(i * 7.3), n = bignum_afford_geometric(money, 15, 1.15, i);
        text += bignum_format_sci(n, 6) + " ";
        test_ok(bignum_lte(bignum_sum_geometric(n, 15, 1.15, i), money) && bignum_gt(bignum_sum_geometric(n + 1, 15, 1.15, i), money), "afford geometric " + string(i));
        n = bignum_afford_arithmetic(money, 100, 25, i);
        text += bignum_format_sci(n, 6) + "\n";
        if (n < test_e(1, 15)) test_ok(bignum_lte(bignum_sum_arithmetic(n, 100, 25, i), money) && bignum_gt(bignum_sum_arithmetic(n + 1, 100, 25, i), money), "afford arithmetic " + string(i));
    }
    test_sum("idle", text);
}

/// The fixed integer checks, once in GML and once native (where the extension is): both must give the same text.
function test_integers() {
    bignum_int_use_gml(true);
    var t_gml = test_integers_run();
    bignum_int_use_gml(false);
    test_log("big integers native: " + (bignum_int_is_native() ? "yes" : "no (GML only)"));
    var t = test_integers_run();
    test_same(t, t_gml, "native and GML big integers agree");
    var err = "";
    try { bignum_int_div(1, 0); } catch (e) { err = "div"; }
    try { bignum_int_sqrt(-4); } catch (e) { err += " sqrt"; }
    try { bignum_int_add("12a", 1); } catch (e) { err += " text"; }
    test_same(err, "div sqrt text", "errors are thrown");
    test_ok(bignum_int_is("-42") && !bignum_int_is("042") && !bignum_int_is("-0") && !bignum_int_is(42), "plain form");
    test_same(bignum_int_cmp("-100", "-99"), -1, "cmp negatives");
    test_same(bignum_int_cmp("100", "99"), 1, "cmp lengths");
    test_same(bignum_int_cmp("+0099", 99), 0, "cmp other forms");
    test_sum("integers", t);
}

function test_integers_run() {
    var text = "", a, b, q;
    var two200 = "1606938044258990275541962092341162602522202993782792835301376";
    var f100 = "93326215443944152681699238856266700490715968264381621468592963895217599993229915608941463976156518286253697920827223758251185210916864000000000000000000000000";
    a = bignum_int_pow(2, 200);
    test_same(bignum_int_to_string(a), two200, "2^200");
    b = bignum_int_factorial(100);
    test_same(bignum_int_to_string(b), f100, "100!");
    test_same(bignum_int_to_string(bignum_int_div(bignum_int_mul(a, b), b)), two200, "2^200 * 100! / 100!");
    test_same(bignum_int_to_string(bignum_int_div(-7, 2)), "-3", "-7 div 2");
    test_same(bignum_int_to_string(bignum_int_mod(-7, 2)), "-1", "-7 mod 2");
    test_same(bignum_int_to_string(bignum_int_div(7, -2)), "-3", "7 div -2");
    test_same(bignum_int_to_string(bignum_int_mod(7, -2)), "1", "7 mod -2");
    test_same(bignum_int_to_string(bignum_int_div("100000000000000000000000000000", "-99999999999999999999")), "-1000000000", "long division with a 3-group divisor");
    test_same(bignum_int_to_string(bignum_int_mod("100000000000000000000000000000", "99999999999999999999")), "1000000000", "its remainder");
    var g = bignum_int_gcd(bignum_int_mul(bignum_int_pow(2, 100), bignum_int_pow(3, 50)), bignum_int_mul(bignum_int_pow(2, 60), bignum_int_pow(3, 80)));
    test_same(bignum_int_to_string(g), bignum_int_to_string(bignum_int_mul(bignum_int_pow(2, 60), bignum_int_pow(3, 50))), "gcd");
    test_same(bignum_int_to_string(bignum_int_sqrt(bignum_int_pow(10, 100))), "1" + string_repeat("0", 50), "sqrt 10^100");
    test_same(bignum_int_to_string(bignum_int_sqrt(bignum_int_sub(bignum_int_pow(10, 100), 1))), string_repeat("9", 50), "sqrt 10^100 - 1");
    test_same(bignum_int_to_string(bignum_int_sqrt(1)), "1", "sqrt 1");
    test_same(bignum_int_to_string(bignum_int_sqrt(99)), "9", "sqrt 99");
    test_same(bignum_int_format(1234567), "1,234,567", "format");
    test_same(bignum_int_format(-1000), "-1,000", "format -1000");
    test_same(bignum_int_format(100), "100", "format 100");
    var big = int64(9007199254740992) + int64(1);
    test_same(bignum_int_to_string(big), "9007199254740993", "int64 above 2^53");
    test_same(bignum_int_to_string(test_e(1, 20)), "100000000000000000000", "1e20");
    test_same(bignum_int_to_string(power(2, 60)), "1152921504606846976", "2^60 as a number");
    test_same(bignum_int_to_string(-12.9), "-12", "a fraction is cut off");
    test_same(bignum_int_to_string("1.5e3"), "1500", "1.5e3");
    test_same(bignum_int_to_string("12.9"), "12", "12.9");
    test_same(bignum_int_to_string("-0"), "0", "-0");
    test_same(bignum_int_to_string("  000042 "), "42", "leading zeros and spaces");
    test_ok(is_undefined(bignum_int_from_string("12a")) && is_undefined(bignum_int_from_string("")) && is_undefined(bignum_int_from_string("1e")), "not numbers");
    test_same(bignum_int_to_string(bignum("1.5e30")), "1500000000000000000000000000000", "from a bignum");
    test_same(bignum_to_string(bignum_int_to_bignum(bignum_int_pow(10, 50))), "1e50", "to a bignum");
    test_same(bignum_int_to_real(bignum_int_pow(2, 70)), power(2, 70), "to a number");
    test_same(bignum_int_digits(bignum_int_pow(10, 50)), 51, "digits");
    test_same(bignum_int_digits(0), 1, "digits of 0");
    test_ok(bignum_int_lt(-5, 3) && bignum_int_gt(bignum_int_pow(10, 30), bignum_int_pow(10, 29)) && bignum_int_eq("123", 123) && bignum_int_lte(4, 4) && bignum_int_gte(4, 4), "comparisons");
    test_ok(bignum_int_is_even(bignum_int_pow(2, 90)) && !bignum_int_is_even(bignum_int_add(bignum_int_pow(2, 90), 1)), "even");
    test_ok(bignum_int_is(bignum_int(5)) && !bignum_int_is([1, 2]) && !bignum_int_is(5), "bignum_int_is");
    test_same(bignum_int_sign(bignum_int_neg(5)), -1, "neg");
    test_same(bignum_int_to_string(bignum_int_abs(-5)), "5", "abs");
    a = bignum_int(5);
    b = bignum_int_add(a, 1);
    test_same(bignum_int_to_string(a), "5", "inputs are not changed");
    text += bignum_int_to_string(bignum_int_factorial(300)) + "\n" + bignum_int_to_string(bignum_int_pow(3, 1000)) + "\n";
    text += bignum_int_to_string(bignum_int_sqrt(bignum_int_factorial(200))) + "\n";
    q = bignum_int_divmod(bignum_int_factorial(250), bignum_int_pow(7, 90));
    text += bignum_int_to_string(q[0]) + " " + bignum_int_to_string(q[1]) + "\n";
    return text;
}

/// Schoolbook product by rows of one group, to check the fast product against.
function test_slow_mul(a, b) {
    a = __bignum_int_parse(a);
    b = __bignum_int_parse(b);
    var r = "0", j;
    for (j = 0; j < array_length(b.d); j++) {
        var row = __bignum_int_shift(__bignum_int_mul_small(a.d, b.d[j]), j);
        r = bignum_int_add(r, { s: (array_length(row) == 0) ? 0 : 1, d: row });
    }
    return (a.s * b.s < 0) ? bignum_int_neg(r) : r;
}

function test_random_integers() {
    bignum_int_use_gml(true);
    var t_gml = test_random_integers_run();
    bignum_int_use_gml(false);
    var t = test_random_integers_run();
    test_same(t, t_gml, "native and GML agree on random integers");
    test_sum("random_integers", t);
}

function test_random_integers_run() {
    var o = { rng: 31337 }, text = "", i, a, b, la, lb, p, qr;
    for (i = 0; i < 150; i++) {
        la = 1 + test_rand(o, (i < 100) ? 12 : 130);
        lb = 1 + test_rand(o, (i < 100) ? 12 : 130);
        a = test_rand_int(o, la);
        b = test_rand_int(o, lb);
        p = bignum_int_mul(a, b);
        qr = bignum_int_divmod(a, b);
        if (!test_ok(bignum_int_eq(bignum_int_div(p, b), a), "a * b / b = a (" + string(la) + ", " + string(lb) + " groups)")) break;
        test_ok(bignum_int_eq(bignum_int_add(bignum_int_mul(qr[0], b), qr[1]), a), "q * b + r = a");
        test_ok(bignum_int_lt(bignum_int_abs(qr[1]), bignum_int_abs(b)), "|r| < |b|");
        test_ok(bignum_int_eq(bignum_int_add(bignum_int_sub(a, b), b), a), "a - b + b = a");
        if (la >= 48 && lb >= 48) test_ok(bignum_int_eq(p, test_slow_mul(a, b)), "Karatsuba = schoolbook");
        test_ok(bignum_int_eq(bignum_int_from_string(bignum_int_to_string(a)), a), "string round trip");
        if (i < 60) text += bignum_int_to_string(p) + " " + bignum_int_to_string(qr[0]) + " " + bignum_int_to_string(qr[1]) + "\n";
    }
    // divisors whose first group is small: the guesses work hardest there
    for (i = 0; i < 40; i++) {
        a = test_rand_int(o, 20);
        b = test_rand_int(o, 3 + (i mod 5), 1);
        qr = bignum_int_divmod(a, b);
        test_ok(bignum_int_eq(bignum_int_add(bignum_int_mul(qr[0], b), qr[1]), a), "q * b + r = a, small first group");
        text += bignum_int_to_string(qr[1]) + "\n";
    }
    return text;
}

/// The demo's game played by its bot for two minutes of game time at a fixed step.
function test_demo_run() {
    global.demo = demo_game();
    var D = global.demo, i, text = "", marks = [10, 30, 60, 90, 120];
    for (i = 1; i <= 7200; i++) {
        demo_tick(1 / 60);
        if (array_contains(marks, i / 60)) text += string(i / 60) + " s: " + bignum_format_sci(D.gold, 6) + " gold, " + string(D.tiers[0].bought) + " miners, Faster " + string(D.faster) + "\n";
    }
    test_log("demo after 2 minutes: " + bignum_format(D.gold) + " gold (" + bignum_format_sci(D.gold) + ")");
    test_ok(bignum_gt(D.gold, bignum("1e100")), "the demo passes 1e100 in two minutes");
    test_sum("demo", text);
    delete global.demo;
    global.demo = undefined;
}

function test_speed() {
    var n = 100000, i, t0, e, line, ns = [], names = [], v = 0, a = bignum("1.5e300"), b = bignum("2.5e298"), out = [0, 0], r = 1.5, L = [];
    t0 = get_timer();
    for (i = 0; i < n; i++) { }
    e = get_timer() - t0;
    t0 = get_timer();
    for (i = 0; i < n; i++) v = r + r;
    array_push(names, "GML number +"); array_push(ns, (get_timer() - t0 - e) * 1000 / n);
    t0 = get_timer();
    for (i = 0; i < n; i++) out = bignum_add(a, b);
    array_push(names, "bignum_add (new)"); array_push(ns, (get_timer() - t0 - e) * 1000 / n);
    out = [0, 0];
    t0 = get_timer();
    for (i = 0; i < n; i++) bignum_add(a, b, out);
    array_push(names, "bignum_add (out)"); array_push(ns, (get_timer() - t0 - e) * 1000 / n);
    t0 = get_timer();
    for (i = 0; i < n; i++) bignum_mul(a, b, out);
    array_push(names, "bignum_mul (out)"); array_push(ns, (get_timer() - t0 - e) * 1000 / n);
    t0 = get_timer();
    for (i = 0; i < n; i++) bignum_mul(a, 1.0001, out);
    array_push(names, "bignum_mul by a number"); array_push(ns, (get_timer() - t0 - e) * 1000 / n);
    t0 = get_timer();
    for (i = 0; i < n; i++) v = bignum_cmp(a, b);
    array_push(names, "bignum_cmp"); array_push(ns, (get_timer() - t0 - e) * 1000 / n);
    t0 = get_timer();
    for (i = 0; i < n; i++) bignum_pow10(i * 0.37, out);
    array_push(names, "bignum_pow10"); array_push(ns, (get_timer() - t0 - e) * 1000 / n);
    t0 = get_timer();
    for (i = 0; i < n / 10; i++) v = bignum_format(a);
    array_push(names, "bignum_format"); array_push(ns, (get_timer() - t0 - e / 10) * 10000 / n);
    t0 = get_timer();
    for (i = 0; i < n / 10; i++) v = bignum_to_string(a);
    array_push(names, "bignum_to_string"); array_push(ns, (get_timer() - t0 - e / 10) * 10000 / n);
    // an idle game's update: 10000 producers, each income * dt added to its stock
    for (i = 0; i < 10000; i++) array_push(L, bignum_make(1 + (i mod 9), i mod 300));
    var inc = bignum(test_e(1.5, 20)), frames = 10;
    t0 = get_timer();
    repeat (frames) for (i = 0; i < 10000; i++) {
        bignum_mul(L[i], 1.0001, L[i]);
        bignum_add(L[i], inc, L[i]);
    }
    var ms = (get_timer() - t0) / 1000 / frames;
    line = "SPEED ns each:";
    for (i = 0; i < array_length(ns); i++) line += " " + names[i] + " " + string_format(ns[i], 1, 0) + ";";
    test_speed_line(line);
    test_speed_line("SPEED 10000 bignums multiplied and added in place: " + string_format(ms, 1, 2) + " ms a frame (" + string_format(ms / 16.667 * 100, 1, 0) + "% of a 60 fps frame); "
        + string_format(10000 * 4 / ms, 1, 0) + " of these updates fit in a quarter of a frame");
    test_ok(ms > 0, "measured");
}

function test_speed_int() {
    if (bignum_int_is_native()) {
        // every call native, also the short ones it would leave to GML on Android
        var keep = global.__bignum_int_min;
        test_speed_line("SPEED big integers: GML below " + string(keep) + " digits");
        global.__bignum_int_min = 0;
        test_speed_int_run("native");
        global.__bignum_int_min = keep;
    }
    bignum_int_use_gml(true);
    test_speed_int_run("GML");
    bignum_int_use_gml(false);
}

function test_speed_int_run(how) {
    var o = { rng: 5 }, sizes = [10, 100, 1000, 10000], line = "SPEED big integers (" + how + "), us each:", i, a, b;
    for (i = 0; i < array_length(sizes); i++) {
        var limbs = ceil(sizes[i] / 7);
        a = test_rand_int(o, limbs);
        b = test_rand_int(o, limbs);
        line += " " + string(sizes[i]) + " digits: add " + string_format(test_us(bignum_int_add, a, b), 1, 1);
        line += ", mul " + string_format(test_us(bignum_int_mul, a, b), 1, 1);
        line += ", div (" + string(sizes[i] * 2) + " by " + string(sizes[i]) + ") " + string_format(test_us(bignum_int_div, bignum_int_mul(a, b), b), 1, 1);
        line += ", cmp " + string_format(test_us(bignum_int_cmp, a, b), 1, 1);
        line += ", format " + string_format(test_us(bignum_int_format, a, ","), 1, 1) + ";";
    }
    test_speed_line(line);
    var t0 = get_timer();
    bignum_int_factorial(1000);
    test_speed_line("SPEED (" + how + ") 1000! (2568 digits): " + string_format((get_timer() - t0) / 1000, 1, 2) + " ms; 2^10000: " + string_format(test_time_pow() / 1000, 1, 2) + " ms");
    test_ok(true, "measured");
}

/// Microseconds for one fn(a, b), run again and again for at least 30 ms (the browser's clock has steps of 0.1 ms).
function test_us(fn, a, b) {
    var n = 0, t0 = get_timer(), t;
    do {
        fn(a, b);
        n++;
        t = get_timer() - t0;
    } until (t >= 30000);
    return t / n;
}

function test_time_pow() {
    var t0 = get_timer();
    bignum_int_pow(2, 10000);
    return get_timer() - t0;
}

function test_three(a, b, c) {
    return a;
}

/// What GML's own steps cost here, to read the bignum timings against.
function test_basics() {
    var n = 200000, i, t0, e, v = 0, arr = [1, 2], s = { v: 1 }, line = "SPEED GML here, ns each:";
    t0 = get_timer();
    for (i = 0; i < n; i++) { }
    e = get_timer() - t0;
    t0 = get_timer();
    for (i = 0; i < n; i++) v = test_three(i, arr, 2);
    line += " function call " + string_format((get_timer() - t0 - e) * 1000 / n, 1, 0);
    t0 = get_timer();
    for (i = 0; i < n; i++) v = global.__bignum_p10[410];
    line += ", global array read " + string_format((get_timer() - t0 - e) * 1000 / n, 1, 0);
    t0 = get_timer();
    for (i = 0; i < n; i++) v = arr[1];
    line += ", local array read " + string_format((get_timer() - t0 - e) * 1000 / n, 1, 0);
    t0 = get_timer();
    for (i = 0; i < n; i++) arr[@ 1] = i;
    line += ", array write " + string_format((get_timer() - t0 - e) * 1000 / n, 1, 0);
    t0 = get_timer();
    for (i = 0; i < n; i++) v = is_array(arr);
    line += ", is_array " + string_format((get_timer() - t0 - e) * 1000 / n, 1, 0);
    t0 = get_timer();
    for (i = 0; i < n; i++) v = s.v;
    line += ", struct field " + string_format((get_timer() - t0 - e) * 1000 / n, 1, 0);
    t0 = get_timer();
    for (i = 0; i < n; i++) v = [0, 0];
    line += ", new [0, 0] " + string_format((get_timer() - t0 - e) * 1000 / n, 1, 0);
    t0 = get_timer();
    for (i = 0; i < n; i++) v = (i - 1) * 1000000000000000.0 >= 0;
    line += ", (a - 1) * scale >= 0 " + string_format((get_timer() - t0 - e) * 1000 / n, 1, 0);
    test_speed_line(line);
    test_ok(v != -1, "measured");
}
