# Writes docs/API.md from the /// comments of the library's scripts. Run it after changing them:
#   python tools/make_api_docs.py
import os, re

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
S = os.path.join(ROOT, "source", "GMBigNum_gml", "scripts")
FILES = [("GMBigNum_fast", "Fast bignums (script GMBigNum_fast)"), ("GMBigNum_int", "Exact big integers (script GMBigNum_int)")]

out = ["# GMBigNum API", "",
       "Written by `tools/make_api_docs.py` from the comments in the scripts; edit those, not this file.", "",
       "Parameters in [brackets] can be left out.", "",
       "- A **bignum** is an array `[mantissa, exponent]`. Every function takes bignums, plain numbers and numeric strings. "
       "Functions that make a bignum take an optional last argument `out`, an existing bignum to write the answer into "
       "(it may be one of the inputs): `bignum_add(gold, income, gold)` adds in place and makes no garbage.",
       "- A **big integer** is decimal text such as `\"-1234567890123456789012345\"`. Every `bignum_int_*` function takes big "
       "integers, digit strings in any form, whole numbers, int64 and bignums.", "",
       "Constants: `BIGNUM_VERSION` (\"1.0.0\"), `BIGNUM_EXP_LIMIT` (the largest exponent, 9e15), `BIGNUM_MAX_DIGITS` (17), "
       "and the styles of `bignum_format_as`: `BIGNUM_STYLE_SHORT` (0), `BIGNUM_STYLE_SCIENTIFIC` (1), `BIGNUM_STYLE_ENGINEERING` (2), "
       "`BIGNUM_STYLE_WORDS` (3), `BIGNUM_STYLE_PLAIN` (4).", ""]
count = 0
for name, title in FILES:
    out += ["# " + title, ""]
    skip = False
    lines = open(os.path.join(S, name, name + ".gml"), encoding="utf-8").read().splitlines()
    doc = []
    for line in lines:
        t = line.strip()
        sec = re.match(r"// ---- (.+?) -+$", t)
        if sec:
            skip = sec.group(1) in ("inside",) or sec.group(1).startswith("the pure GML")
            if skip:
                continue
            out += ["## " + sec.group(1)[0].upper() + sec.group(1)[1:], ""]
            continue
        if t.startswith("///"):
            doc.append(t[3:].strip())
            continue
        if skip:
            doc = []
            continue
        if t.startswith("function ") and doc and doc[0].startswith("@func"):
            call = doc[0][5:].strip()
            desc, ret = [], ""
            for d in doc[1:]:
                if d.startswith("@desc"):
                    desc.append(d[5:].strip())
                elif d.startswith("@returns"):
                    m = re.match(r"@returns \{(.+?)\}\s*(.*)", d)
                    if m:
                        ret = ("`" + m.group(1) + "` " + m.group(2)).strip()
                else:
                    desc.append(d)
            out += ["### " + call.split("(")[0], "", "`" + call + "`", ""]
            if desc:
                out += [" ".join(desc), ""]
            if ret:
                out += ["Returns " + ret, ""]
            count += 1
        doc = []
text = re.sub(r"## [^\n]*\n\n(?=## )", "", "\n".join(out))
open(os.path.join(ROOT, "docs", "API.md"), "w", encoding="utf-8", newline="\n").write(text.rstrip() + "\n")
print("docs/API.md:", count, "functions")
