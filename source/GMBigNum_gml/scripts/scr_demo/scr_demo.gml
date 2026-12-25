// The demo: a small idle game whose numbers race into the e100s and beyond.
// Eight tiers of machines: tier 1 makes gold, every other tier makes machines of the tier below. Each machine you buy
// makes its tier 12% stronger, and "Faster" makes everything 58% stronger. Auto-buy plays by itself.
// Every number of the game is a bignum; the costs grow by a power of ten per purchase, so a few minutes pass 1e308,
// the end of GameMaker's own numbers.

#macro DEMO_TIERS 8
#macro DEMO_RATE 5
#macro DEMO_SMALL 0.4  // scales of the one font: small text
#macro DEMO_ROW 0.6    // the rows of machines

/// Whether a switch is on: environment GMBIGNUM_<NAME>=1, the argument -name, name=1 in a browser's address, or the
/// word in an included file demo_switches.txt.
function demo_switch(name) {
    var i, t, f;
    if (os_browser == browser_not_a_browser) if (environment_get_variable("GMBIGNUM_" + string_upper(name)) != "") return true;
    for (i = 0; i <= parameter_count(); i++) {
        t = parameter_string(i);
        if (t == "-" + name || string_pos(name + "=", t) > 0) return true;
    }
    if (os_browser == browser_not_a_browser && file_exists("demo_switches.txt")) {
        f = file_text_open_read("demo_switches.txt");
        t = file_text_read_string(f);
        file_text_close(f);
        return string_pos(name, t) > 0;
    }
    return false;
}

/// A new game. The demo's whole state is global.demo.
function demo_game() {
    var g = {
        gold: bignum(10),
        tiers: [],
        faster: 0,             // "Faster" bought
        faster_cost: 2,        // log10 of its price
        style: BIGNUM_STYLE_SHORT,
        auto: true,
        warp: 1,
        frame: 0,
        seconds: 0,
        stress: false,
        stress_n: 10000,
        stress_ms: 0,
        stress_list: [],
        step_us: 0,
        shots: false,
        buttons: [],
        income: bignum(0),
        best_log: 1
    };
    var names = ["Miner", "Drill", "Forge", "Factory", "Port", "Planet", "Star", "Galaxy"];
    var base = [1, 2, 4, 6, 9, 13, 18, 24];          // log10 of the first price
    var growth = [0.15, 0.25, 0.35, 0.45, 0.6, 0.75, 0.9, 1.1];  // log10 of the price step
    for (var i = 0; i < DEMO_TIERS; i++) {
        array_push(g.tiers, { name: names[i], count: bignum(0), bought: 0, base: base[i], growth: growth[i], mult: bignum(1) });
    }
    return g;
}

function demo_begin(shots) {
    global.demo = demo_game();
    global.demo.shots = shots;
    demo_buttons();
}

/// log10 of the price of the next machine of a tier.
function demo_price_log(t) {
    return t.base + t.bought * t.growth * (1 + t.bought / 1000);
}

function demo_buy_tier(i) {
    var D = global.demo, t = D.tiers[i];
    var price = bignum_pow10(demo_price_log(t));
    if (bignum_lt(D.gold, price)) return false;
    bignum_sub(D.gold, price, D.gold);
    bignum_add(t.count, 1, t.count);
    t.bought += 1;
    return true;
}

function demo_buy_faster() {
    var D = global.demo, price = bignum_pow10(D.faster_cost);
    if (bignum_lt(D.gold, price)) return false;
    bignum_sub(D.gold, price, D.gold);
    D.faster += 1;
    D.faster_cost += 0.5 + 0.1 * D.faster;
    return true;
}

/// One frame of the game, dt seconds (times the warp).
function demo_tick(dt) {
    var D = global.demo, i, t, prod = [0, 0];
    D.frame += 1;
    D.seconds += dt;
    var boost = D.faster * 0.2;
    for (i = 0; i < DEMO_TIERS; i++) {
        t = D.tiers[i];
        if (t.count[0] == 0) continue;
        bignum_pow10(t.bought * 0.05 + boost, t.mult);
        bignum_mul(t.count, t.mult, prod);
        bignum_mul(prod, dt * DEMO_RATE, prod);
        if (i == 0) {
            bignum_add(D.gold, prod, D.gold);
            bignum_mul(t.count, t.mult, D.income);
            bignum_mul(D.income, DEMO_RATE, D.income);
        } else {
            bignum_add(D.tiers[i - 1].count, prod, D.tiers[i - 1].count);
        }
    }
    // the bot: four times a second, one of each machine it can pay for, the best first, then Faster
    if (D.auto && (D.frame mod 15) == 0) {
        for (i = DEMO_TIERS - 1; i >= 0; i--) demo_buy_tier(i);
        demo_buy_faster();
    }
    D.best_log = max(D.best_log, bignum_log10(D.gold));
}

/// The buttons along the top: [label, action, is it on?]
function demo_buttons() {
    var D = global.demo, list = [
        ["Style: " + demo_style_name(D.style), function() { global.demo.style = (global.demo.style + 1) mod 5; demo_buttons(); }, undefined],
        ["Auto-buy", function() { global.demo.auto = !global.demo.auto; }, function() { return global.demo.auto; }],
        ["Warp x" + string(D.warp), function() { global.demo.warp = (global.demo.warp >= 100) ? 1 : global.demo.warp * 10; demo_buttons(); }, function() { return global.demo.warp > 1; }],
        ["Mine +10%", function() { bignum_add(global.demo.gold, bignum_add(bignum_mul(global.demo.gold, 0.1), 1), global.demo.gold); }, undefined],
        ["Faster", function() { demo_buy_faster(); }, undefined],
        ["Stress test", function() { global.demo.stress = !global.demo.stress; }, function() { return global.demo.stress; }],
        ["Reset", function() { var s = global.demo.style; global.demo = demo_game(); global.demo.style = s; demo_buttons(); }, undefined]
    ], i, xx = 8, w;
    D.buttons = [];
    draw_set_font(fnt_demo);
    for (i = 0; i < array_length(list); i++) {
        w = max(96, string_width(list[i][0]) * DEMO_SMALL + 24);
        array_push(D.buttons, { label: list[i][0], act: list[i][1], on: list[i][2], bx: xx, by: 8, bw: w, bh: 32 });
        xx += w + 6;
    }
}

function demo_style_name(s) {
    var names = ["short", "scientific", "engineering", "words", "plain"];
    return names[s];
}

function demo_text(num) {
    return bignum_format_as(num, global.demo.style, 2);
}

/// Which button is at a point, -1 if none.
function demo_button_at(px, py) {
    var bs = global.demo.buttons, i, b;
    for (i = 0; i < array_length(bs); i++) {
        b = bs[i];
        if (px >= b.bx && py >= b.by && px < b.bx + b.bw && py < b.by + b.bh) return i;
    }
    return -1;
}

function demo_step() {
    var D = global.demo, i, t0 = get_timer();
    if (mouse_check_button_pressed(mb_left)) {
        var mx = device_mouse_x_to_gui(0), my = device_mouse_y_to_gui(0);
        i = demo_button_at(mx, my);
        if (i >= 0) D.buttons[i].act();
        // the Buy buttons of the rows
        for (i = 0; i < DEMO_TIERS; i++) {
            var ry = 200 + i * 52;
            if (mx >= 1120 && mx < 1260 && my >= ry && my < ry + 40) demo_buy_tier(i);
        }
    }
    if (keyboard_check_pressed(ord("S"))) D.buttons[0].act();
    if (keyboard_check_pressed(ord("A"))) D.auto = !D.auto;
    if (keyboard_check_pressed(vk_space)) D.buttons[3].act();
    demo_tick(D.warp / 60);
    D.step_us = get_timer() - t0;
    if (D.stress) demo_stress();
}

/// The stress test: thousands of bignums updated every frame, as a big idle game would.
function demo_stress() {
    var D = global.demo, i, n = D.stress_n, L = D.stress_list;
    if (array_length(L) != n) {
        L = array_create(n);
        for (i = 0; i < n; i++) L[i] = bignum_make(1 + (i mod 9), i mod 300);
        D.stress_list = L;
    }
    var t0 = get_timer(), inc = bignum(test_e(1.5, 20));
    for (i = 0; i < n; i++) {
        bignum_mul(L[i], 1.0001, L[i]);
        bignum_add(L[i], inc, L[i]);
    }
    D.stress_ms = (get_timer() - t0) / 1000;
}

/// Text in the demo's one font (baked at 40 px) at a scale; with `width`, scaled down further to fit it.
function demo_say(xx, yy, text, sc, width = 0) {
    var s = sc;
    if (width > 0) s = min(sc, width / max(1, string_width(text)));
    draw_text_transformed(xx, yy + (sc - s) * string_height("0") / 2, text, s, s, 0);
}

function demo_draw() {
    var D = global.demo, i, b, t;
    draw_clear(#1d2430);
    draw_set_font(fnt_demo);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    // buttons
    for (i = 0; i < array_length(D.buttons); i++) {
        b = D.buttons[i];
        var on = !is_undefined(b.on) && b.on();
        draw_set_colour(on ? #3f8f5f : #3a4456);
        draw_rectangle(b.bx, b.by, b.bx + b.bw, b.by + b.bh, false);
        draw_set_colour(c_white);
        draw_set_halign(fa_center);
        demo_say(b.bx + b.bw / 2, b.by + 5, b.label, DEMO_SMALL);
        draw_set_halign(fa_left);
    }
    // gold
    draw_set_colour(#ffd75e);
    demo_say(24, 52, demo_text(D.gold) + " gold", 1, 1230);
    draw_set_colour(#b8c4d8);
    demo_say(28, 112, "+" + demo_text(D.income) + " a second    time " + string(floor(D.seconds)) + " s    Faster x" + string(D.faster)
        + " (next " + demo_text(bignum_pow10(D.faster_cost)) + ")", DEMO_SMALL, 1230);
    demo_say(28, 134, "the same gold:  " + bignum_format(D.gold) + "   |   " + bignum_format_sci(D.gold) + "   |   " + bignum_format_eng(D.gold) + "   |   " + bignum_format_words(D.gold), DEMO_SMALL, 1230);
    // tiers
    draw_set_colour(#7f8ba0);
    demo_say(24, 176, "machine", DEMO_SMALL);
    demo_say(200, 176, "owned", DEMO_SMALL);
    demo_say(460, 176, "bought", DEMO_SMALL);
    demo_say(560, 176, "each makes", DEMO_SMALL);
    demo_say(820, 176, "price", DEMO_SMALL);
    for (i = 0; i < DEMO_TIERS; i++) {
        t = D.tiers[i];
        var ry = 200 + i * 52, price = bignum_pow10(demo_price_log(t)), can = bignum_gte(D.gold, price);
        draw_set_colour((i mod 2 == 0) ? #242d3b : #212937);
        draw_rectangle(16, ry - 4, 1264, ry + 44, false);
        draw_set_colour(c_white);
        demo_say(24, ry + 4, t.name, DEMO_ROW);
        demo_say(200, ry + 4, demo_text(t.count), DEMO_ROW, 250);
        demo_say(460, ry + 12, string(t.bought), DEMO_SMALL);
        draw_set_colour(#9fd3a8);
        demo_say(560, ry + 10, demo_text(bignum_mul(t.mult, DEMO_RATE)) + ((i == 0) ? " gold/s" : " " + demo_plural(D.tiers[i - 1].name) + "/s"), DEMO_SMALL, 250);
        draw_set_colour(can ? #ffd75e : #8a93a3);
        demo_say(820, ry + 4, demo_text(price), DEMO_ROW, 290);
        draw_set_colour(can ? #3f8f5f : #3a4456);
        draw_rectangle(1120, ry, 1260, ry + 40, false);
        draw_set_colour(c_white);
        draw_set_halign(fa_center);
        demo_say(1190, ry + 12, "Buy", DEMO_SMALL);
        draw_set_halign(fa_left);
    }
    // footer
    draw_set_colour(#7f8ba0);
    var line = "GMBigNum " + BIGNUM_VERSION + "    step " + string(D.step_us) + " us    largest gold so far 1e" + string(floor(D.best_log));
    if (D.stress) line += "    stress: " + string(D.stress_n) + " bignums multiplied and added in " + string_format(D.stress_ms, 1, 2) + " ms";
    demo_say(24, 628, line, DEMO_SMALL);
    demo_say(24, 652, "exact integer: " + string(D.faster) + "! = " + demo_short_digits(bignum_int_to_string(bignum_int_factorial(D.faster))), DEMO_SMALL);
    demo_say(24, 676, "S style, A auto-buy, Space mine. Uses GMBigNum by Kaguva Games.", DEMO_SMALL);
}

function demo_plural(name) {
    return (string_char_at(name, string_length(name)) == "y") ? string_copy(name, 1, string_length(name) - 1) + "ies" : name + "s";
}

function demo_short_digits(s) {
    var n = string_length(s);
    if (n <= 60) return s;
    return string_copy(s, 1, 28) + "..." + string_copy(s, n - 27, 28) + " (" + string(n) + " digits)";
}
