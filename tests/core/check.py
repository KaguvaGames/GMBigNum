"""Random check of the native core against Python's integers.   python3 check.py ./core_test [rounds]"""
import math, random, subprocess, sys

sys.set_int_max_str_digits(0)

exe = sys.argv[1]
rounds = int(sys.argv[2]) if len(sys.argv) > 2 else 3000
rng = random.Random(20261225)


def num(maxd):
    d = rng.choice([1, 2, 5, 9, 10, 18, 19, 27, 40, 100, 361, 400, 1000, maxd])
    d = rng.randint(1, max(1, d))
    v = rng.randint(10 ** (d - 1) if d > 1 else 0, 10 ** d - 1)
    if rng.random() < 0.2:  # many 9s and 0s, where carries and borrows run long
        v = int(rng.choice("90") * d) if d > 0 else 0
    return -v if rng.random() < 0.4 else v


def tdiv(a, b):
    q = abs(a) // abs(b)
    return q if (a < 0) == (b < 0) else -q


cases, want = [], []
for i in range(rounds):
    op = rng.choice(["add", "sub", "mul", "div", "mod", "cmp", "pow", "sqrt", "gcd", "fmt", "kara", "digits"])
    a, b = num(3000), num(3000)
    if op in ("div", "mod") and b == 0:
        b = 7
    if op == "add": cases.append(f"add {a} {b}"); want.append(str(a + b))
    elif op == "sub": cases.append(f"sub {a} {b}"); want.append(str(a - b))
    elif op == "mul": cases.append(f"mul {a} {b}"); want.append(str(a * b))
    elif op == "div": cases.append(f"div {a} {b}"); want.append(str(tdiv(a, b)))
    elif op == "mod": cases.append(f"mod {a} {b}"); want.append(str(a - tdiv(a, b) * b))
    elif op == "cmp": cases.append(f"cmp {a} {b}"); want.append(str((a > b) - (a < b)))
    elif op == "pow":
        a = num(30); p = rng.randint(0, 60); cases.append(f"pow {a} {p}"); want.append(str(a ** p))
    elif op == "sqrt": cases.append(f"sqrt {abs(a)}"); want.append(str(math.isqrt(abs(a))))
    elif op == "gcd": cases.append(f"gcd {a} {b}"); want.append(str(math.gcd(a, b)))
    elif op == "fmt": cases.append(f"fmt {a}"); want.append(f"{a:,}")
    elif op == "digits": cases.append(f"digits {a}"); want.append(str(len(str(abs(a)))))
    elif op == "kara":
        a = abs(num(3000)) * 10 ** 400 + 1; b = abs(num(3000)) * 10 ** 400 + 3; cases.append(f"kara {a} {b}"); want.append("1")
# fixed cases
fixed = [("parse 1.5e3", "1500"), ("parse 12.9", "12"), ("parse -0", "0"), ("parse   0042 ", "42"), ("parse 1e", "ERR"),
         ("parse abc", "ERR"), ("parse -12.9", "-12"), ("parse 9.99e-1", "0"), ("parse +7", "7"), ("parse .5e1", "5"),
         ("fact 100", str(math.factorial(100))), ("fact 0", "1"), ("fact 1000", str(math.factorial(1000))),
         ("div 5 0", "ERR"), ("pow -2 3", "-8"), ("pow -2 4", "16"), ("pow 0 0", "1"), ("sqrt -4", "ERR")]
for c, w in fixed:
    cases.append(c); want.append(w)
out = subprocess.run([exe], input="\n".join(cases) + "\n", capture_output=True, text=True).stdout.split("\n")
bad = 0
for c, w, g in zip(cases, want, out):
    if w != g:
        bad += 1
        if bad <= 10:
            print("FAIL", c[:120], "->", g[:80], "want", w[:80])
print(f"{len(cases) - bad} of {len(cases)} right")
sys.exit(1 if bad else 0)
