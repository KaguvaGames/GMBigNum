// GMBigNum exact integers: the native core (see bn_int.h). Uses GMBigNum by Kaguva Games.
#include "bn_int.h"

#include <algorithm>
#include <cstring>

namespace gmbn
{
namespace
{

void trim(Mag& m)
{
    while (!m.empty() && m.back() == 0)
        m.pop_back();
}

Mag add_mag(const Mag& a, const Mag& b)
{
    const Mag& x = a.size() >= b.size() ? a : b;
    const Mag& y = a.size() >= b.size() ? b : a;
    Mag r(x.size() + 1, 0);
    std::uint32_t c = 0;
    for (std::size_t i = 0; i < x.size(); i++)
    {
        std::uint32_t t = x[i] + (i < y.size() ? y[i] : 0) + c;  // below 2^32: 2 * 10^9 + 1
        c = t >= kBase;
        r[i] = c ? t - kBase : t;
    }
    r[x.size()] = c;
    trim(r);
    return r;
}

// a - b for a >= b
Mag sub_mag(const Mag& a, const Mag& b)
{
    Mag r(a.size(), 0);
    std::int64_t borrow = 0;
    for (std::size_t i = 0; i < a.size(); i++)
    {
        std::int64_t t = static_cast<std::int64_t>(a[i]) - (i < b.size() ? b[i] : 0) - borrow;
        borrow = t < 0;
        r[i] = static_cast<std::uint32_t>(borrow ? t + kBase : t);
    }
    trim(r);
    return r;
}

Mag mul_small(const Mag& a, std::uint32_t k)
{
    if (k == 0 || a.empty())
        return {};
    Mag r(a.size() + 1, 0);
    std::uint64_t c = 0;
    for (std::size_t i = 0; i < a.size(); i++)
    {
        std::uint64_t t = static_cast<std::uint64_t>(a[i]) * k + c;
        r[i] = static_cast<std::uint32_t>(t % kBase);
        c = t / kBase;
    }
    r[a.size()] = static_cast<std::uint32_t>(c);
    trim(r);
    return r;
}

// a = a * k + add, in place
void mul_add_small(Mag& a, std::uint32_t k, std::uint32_t add)
{
    std::uint64_t c = add;
    for (auto& g : a)
    {
        std::uint64_t t = static_cast<std::uint64_t>(g) * k + c;
        g = static_cast<std::uint32_t>(t % kBase);
        c = t / kBase;
    }
    while (c)
    {
        a.push_back(static_cast<std::uint32_t>(c % kBase));
        c /= kBase;
    }
}

std::uint32_t divmod_small(const Mag& a, std::uint32_t k, Mag& q)
{
    q.assign(a.size(), 0);
    std::uint64_t r = 0;
    for (std::size_t i = a.size(); i-- > 0;)
    {
        std::uint64_t t = r * kBase + a[i];
        q[i] = static_cast<std::uint32_t>(t / k);
        r = t % k;
    }
    trim(q);
    return static_cast<std::uint32_t>(r);
}

Mag slice(const Mag& a, std::size_t from, std::size_t to)
{
    to = std::min(to, a.size());
    if (to <= from)
        return {};
    Mag r(a.begin() + static_cast<std::ptrdiff_t>(from), a.begin() + static_cast<std::ptrdiff_t>(to));
    trim(r);
    return r;
}

// r += a * B^shift
void add_shifted(Mag& r, const Mag& a, std::size_t shift)
{
    if (a.empty())
        return;
    if (r.size() < a.size() + shift + 1)
        r.resize(a.size() + shift + 1, 0);
    std::uint32_t c = 0;
    std::size_t i = 0;
    for (; i < a.size(); i++)
    {
        std::uint32_t t = r[i + shift] + a[i] + c;
        c = t >= kBase;
        r[i + shift] = c ? t - kBase : t;
    }
    for (std::size_t k = i + shift; c && k < r.size(); k++)
    {
        std::uint32_t t = r[k] + c;
        c = t >= kBase;
        r[k] = c ? t - kBase : t;
    }
    if (c)
        r.push_back(c);
    trim(r);
}

constexpr std::size_t kKaratsuba = 40;  // groups; below it the schoolbook product is faster

Mag karatsuba(const Mag& a, const Mag& b)
{
    const std::size_t n = std::max(a.size(), b.size());
    const std::size_t h = n / 2;
    if (std::min(a.size(), b.size()) <= h)
    {
        // one number is short: split the long one only
        const Mag& lng = a.size() >= b.size() ? a : b;
        const Mag& sht = a.size() >= b.size() ? b : a;
        Mag r = mul_mag(slice(lng, 0, h), sht);
        add_shifted(r, mul_mag(slice(lng, h, lng.size()), sht), h);
        return r;
    }
    Mag a0 = slice(a, 0, h), a1 = slice(a, h, a.size()), b0 = slice(b, 0, h), b1 = slice(b, h, b.size());
    Mag z0 = mul_mag(a0, b0), z2 = mul_mag(a1, b1);
    Mag z1 = sub_mag(sub_mag(mul_mag(add_mag(a0, a1), add_mag(b0, b1)), z0), z2);
    Mag r = z0;
    add_shifted(r, z1, h);
    add_shifted(r, z2, 2 * h);
    return r;
}

// Knuth's algorithm D in base 10^9, for b of two or more groups
void divmod_mag(const Mag& a, const Mag& b, Mag& q, Mag& r)
{
    const std::size_t n = b.size(), m = a.size() - n;
    const std::uint32_t d = static_cast<std::uint32_t>(kBase / (static_cast<std::uint64_t>(b[n - 1]) + 1));
    Mag u = a, v = b;
    if (d != 1)
    {
        mul_add_small(u, d, 0);
        mul_add_small(v, d, 0);
    }
    u.resize(a.size() + 1, 0);
    q.assign(m + 1, 0);
    const std::uint64_t vt = v[n - 1], vs = v[n - 2];
    for (std::size_t j = m + 1; j-- > 0;)
    {
        const std::uint64_t num = static_cast<std::uint64_t>(u[j + n]) * kBase + u[j + n - 1];
        std::uint64_t qhat = num / vt, rhat = num % vt;
        while (qhat >= kBase || qhat * vs > rhat * kBase + u[j + n - 2])
        {
            qhat--;
            rhat += vt;
            if (rhat >= kBase)
                break;
        }
        // u[j .. j+n] -= qhat * v
        std::uint64_t carry = 0;
        std::int64_t borrow = 0;
        for (std::size_t i = 0; i < n; i++)
        {
            const std::uint64_t p = qhat * v[i] + carry;
            carry = p / kBase;
            std::int64_t t = static_cast<std::int64_t>(u[i + j]) - static_cast<std::int64_t>(p % kBase) - borrow;
            borrow = t < 0;
            u[i + j] = static_cast<std::uint32_t>(borrow ? t + kBase : t);
        }
        std::int64_t top = static_cast<std::int64_t>(u[j + n]) - static_cast<std::int64_t>(carry) - borrow;
        if (top < 0)
        {
            // qhat was one too many: add v back
            qhat--;
            std::uint32_t c = 0;
            for (std::size_t i = 0; i < n; i++)
            {
                std::uint32_t t = u[i + j] + v[i] + c;
                c = t >= kBase;
                u[i + j] = c ? t - kBase : t;
            }
            top += c;
        }
        u[j + n] = static_cast<std::uint32_t>(top);
        q[j] = static_cast<std::uint32_t>(qhat);
    }
    trim(q);
    u.resize(n);
    trim(u);
    if (d != 1)
        divmod_small(u, d, r);
    else
        r = u;
}

Int make(bool neg, Mag m)
{
    Int r;
    r.mag = std::move(m);
    r.neg = neg && !r.mag.empty();
    return r;
}

bool digit(char c) { return c >= '0' && c <= '9'; }
bool space(char c) { return c == ' ' || c == '\t' || c == '\n' || c == '\r'; }

}  // namespace

int compare_mag(const Mag& a, const Mag& b)
{
    if (a.size() != b.size())
        return a.size() > b.size() ? 1 : -1;
    for (std::size_t i = a.size(); i-- > 0;)
        if (a[i] != b[i])
            return a[i] > b[i] ? 1 : -1;
    return 0;
}

Mag mul_schoolbook(const Mag& a, const Mag& b)
{
    if (a.empty() || b.empty())
        return {};
    std::vector<std::uint64_t> acc(a.size() + b.size(), 0);
    for (std::size_t i = 0; i < a.size(); i++)
    {
        std::uint64_t c = 0;
        const std::uint64_t ai = a[i];
        if (ai == 0)
            continue;
        for (std::size_t j = 0; j < b.size(); j++)
        {
            std::uint64_t t = acc[i + j] + ai * b[j] + c;  // < 10^9 + 10^18 + 10^10: fits
            acc[i + j] = t % kBase;
            c = t / kBase;
        }
        for (std::size_t k = i + b.size(); c; k++)
        {
            std::uint64_t t = acc[k] + c;
            acc[k] = t % kBase;
            c = t / kBase;
        }
    }
    Mag r(acc.size());
    for (std::size_t i = 0; i < acc.size(); i++)
        r[i] = static_cast<std::uint32_t>(acc[i]);
    trim(r);
    return r;
}

Mag mul_mag(const Mag& a, const Mag& b)
{
    if (a.empty() || b.empty())
        return {};
    if (a.size() == 1)
        return mul_small(b, a[0]);
    if (b.size() == 1)
        return mul_small(a, b[0]);
    if (std::min(a.size(), b.size()) < kKaratsuba)
        return mul_schoolbook(a, b);
    return karatsuba(a, b);
}

bool parse(std::string_view s, Int& out)
{
    std::size_t i = 0, n = s.size();
    while (i < n && space(s[i]))
        i++;
    while (n > i && space(s[n - 1]))
        n--;
    bool neg = false;
    if (i < n && (s[i] == '+' || s[i] == '-'))
        neg = s[i++] == '-';
    std::string digits;
    std::size_t intDigits = 0, fracDigits = 0;
    while (i < n && digit(s[i]))
    {
        digits += s[i++];
        intDigits++;
    }
    if (i < n && s[i] == '.')
    {
        i++;
        while (i < n && digit(s[i]))
        {
            digits += s[i++];
            fracDigits++;
        }
    }
    if (intDigits + fracDigits == 0)
        return false;
    long long exp = 0;
    if (i < n && (s[i] == 'e' || s[i] == 'E'))
    {
        i++;
        bool eneg = false;
        if (i < n && (s[i] == '+' || s[i] == '-'))
            eneg = s[i++] == '-';
        std::size_t start = i;
        while (i < n && digit(s[i]))
        {
            if (exp < 100000000)
                exp = exp * 10 + (s[i] - '0');
            i++;
        }
        if (i == start)
            return false;
        if (eneg)
            exp = -exp;
    }
    if (i != n)
        return false;
    // keep the digits before the point once the exponent has moved it
    long long keep = static_cast<long long>(intDigits) + exp;
    if (keep > static_cast<long long>(kMaxDigits))
        return false;
    if (keep <= 0)
        digits.clear();
    else if (keep <= static_cast<long long>(digits.size()))
        digits.resize(static_cast<std::size_t>(keep));
    else
        digits.append(static_cast<std::size_t>(keep) - digits.size(), '0');
    std::size_t first = 0;
    while (first < digits.size() && digits[first] == '0')
        first++;
    Mag m;
    m.reserve((digits.size() - first) / kBaseDigits + 1);
    for (std::size_t hi = digits.size(); hi > first;)
    {
        std::size_t lo = hi >= first + kBaseDigits ? hi - kBaseDigits : first;
        std::uint32_t g = 0;
        for (std::size_t k = lo; k < hi; k++)
            g = g * 10 + static_cast<std::uint32_t>(digits[k] - '0');
        m.push_back(g);
        hi = lo;
    }
    trim(m);
    out = make(neg, std::move(m));
    return true;
}

std::string to_string(const Int& v)
{
    if (v.zero())
        return "0";
    std::string s;
    s.reserve(v.mag.size() * kBaseDigits + 1);
    if (v.neg)
        s += '-';
    s += std::to_string(v.mag.back());
    char buf[kBaseDigits];
    for (std::size_t i = v.mag.size() - 1; i-- > 0;)
    {
        std::uint32_t g = v.mag[i];
        for (int k = kBaseDigits - 1; k >= 0; k--)
        {
            buf[k] = static_cast<char>('0' + g % 10);
            g /= 10;
        }
        s.append(buf, kBaseDigits);
    }
    return s;
}

std::string format(const Int& v, std::string_view sep)
{
    std::string t = to_string(v), out;
    std::size_t start = v.neg ? 1 : 0, n = t.size() - start;
    out.reserve(t.size() + (n / 3) * sep.size());
    if (v.neg)
        out += '-';
    for (std::size_t i = 0; i < n; i++)
    {
        if (i > 0 && (n - i) % 3 == 0)
            out.append(sep);
        out += t[start + i];
    }
    return out;
}

std::size_t digits(const Int& v)
{
    if (v.zero())
        return 1;
    return (v.mag.size() - 1) * kBaseDigits + std::to_string(v.mag.back()).size();
}

int compare(const Int& a, const Int& b)
{
    if (a.neg != b.neg)
        return a.neg ? -1 : 1;
    int c = compare_mag(a.mag, b.mag);
    return a.neg ? -c : c;
}

Int add(const Int& a, const Int& b)
{
    if (a.neg == b.neg)
        return make(a.neg, add_mag(a.mag, b.mag));
    int c = compare_mag(a.mag, b.mag);
    if (c == 0)
        return {};
    if (c > 0)
        return make(a.neg, sub_mag(a.mag, b.mag));
    return make(b.neg, sub_mag(b.mag, a.mag));
}

Int sub(const Int& a, const Int& b)
{
    Int nb = b;
    nb.neg = !b.neg && !b.zero();
    return add(a, nb);
}

Int mul(const Int& a, const Int& b) { return make(a.neg != b.neg, mul_mag(a.mag, b.mag)); }

bool divmod(const Int& a, const Int& b, Int& q, Int& r)
{
    if (b.zero())
        return false;
    Mag qm, rm;
    if (compare_mag(a.mag, b.mag) < 0)
    {
        rm = a.mag;
    }
    else if (b.mag.size() == 1)
    {
        std::uint32_t rr = divmod_small(a.mag, b.mag[0], qm);
        if (rr)
            rm.push_back(rr);
    }
    else
    {
        divmod_mag(a.mag, b.mag, qm, rm);
    }
    q = make(a.neg != b.neg, std::move(qm));
    r = make(a.neg, std::move(rm));
    return true;
}

bool pow(const Int& a, std::uint64_t p, Int& out)
{
    if (p == 0)
    {
        out = make(false, Mag{1});
        return true;
    }
    if (a.zero())
    {
        out = {};
        return true;
    }
    if (a.mag.size() == 1 && a.mag[0] == 1)
    {
        out = make(a.neg && (p & 1), Mag(1, 1u));
        return true;
    }
    // about digits(a) * p digits: refuse what can't fit
    if (static_cast<double>(digits(a) - 1) * static_cast<double>(p) > static_cast<double>(kMaxDigits))
        return false;
    const bool odd = (p & 1) != 0;
    Mag r{1}, b = a.mag;
    while (true)
    {
        if (p & 1)
            r = mul_mag(r, b);
        p >>= 1;
        if (!p)
            break;
        b = mul_mag(b, b);
    }
    out = make(a.neg && odd, std::move(r));
    return true;
}

bool isqrt(const Int& a, Int& out)
{
    if (a.neg)
        return false;
    if (a.zero())
    {
        out = {};
        return true;
    }
    // start above the root: 10^ceil(digits / 2), then Newton steps down
    std::size_t d = (digits(a) + 1) / 2;
    Mag x(d / kBaseDigits + 1, 0);
    std::uint32_t top = 1;
    for (std::size_t k = 0; k < d % kBaseDigits; k++)
        top *= 10;
    x.back() = top;
    Int r = make(false, x), q, rem;
    while (true)
    {
        divmod(a, r, q, rem);
        Int nx = add(r, q);
        Mag half;
        divmod_small(nx.mag, 2, half);
        nx = make(false, half);
        if (compare(nx, r) >= 0)
            break;
        r = nx;
    }
    out = r;
    return true;
}

Int gcd(Int a, Int b)
{
    a.neg = b.neg = false;
    while (!b.zero())
    {
        Int q, r;
        divmod(a, b, q, r);
        a = std::move(b);
        b = std::move(r);
        b.neg = false;
    }
    return a;
}

bool factorial(std::uint32_t n, Int& out)
{
    if (n > 1000000)
        return false;
    Mag r{1};
    // multiply in runs that fit one group: fewer passes over the long number
    std::uint64_t run = 1;
    for (std::uint32_t k = 2; k <= n; k++)
    {
        if (run * k >= kBase)
        {
            r = mul_small(r, static_cast<std::uint32_t>(run));
            run = 1;
        }
        run *= k;
    }
    r = mul_small(r, static_cast<std::uint32_t>(run));
    out = make(false, std::move(r));
    return true;
}

}  // namespace gmbn
