// Command-line check of the native core: one operation a line on stdin, the answer on stdout. tests/core/check.py feeds it
// random numbers and compares with Python's own integers.   g++ -O2 -std=c++17 -I<src/core> core_test.cpp bn_int.cpp
#include "bn_int.h"

#include <iostream>
#include <sstream>

using namespace gmbn;

int main()
{
    std::string line;
    while (std::getline(std::cin, line))
    {
        std::istringstream in(line);
        std::string op, as, bs;
        in >> op >> as >> bs;
        Int a, b, q, r;
        if (op == "parse")
        {
            std::cout << (parse(as, a) ? to_string(a) : std::string("ERR")) << "\n";
            continue;
        }
        if (!parse(as, a) || (!bs.empty() && !parse(bs, b)))
        {
            std::cout << "ERR\n";
            continue;
        }
        if (op == "add") std::cout << to_string(add(a, b));
        else if (op == "sub") std::cout << to_string(sub(a, b));
        else if (op == "mul") std::cout << to_string(mul(a, b));
        else if (op == "div") std::cout << (divmod(a, b, q, r) ? to_string(q) : "ERR");
        else if (op == "mod") std::cout << (divmod(a, b, q, r) ? to_string(r) : "ERR");
        else if (op == "cmp") std::cout << compare(a, b);
        else if (op == "pow") std::cout << (pow(a, std::stoull(bs), q) ? to_string(q) : "ERR");
        else if (op == "sqrt") std::cout << (isqrt(a, q) ? to_string(q) : "ERR");
        else if (op == "gcd") std::cout << to_string(gcd(a, b));
        else if (op == "fact") std::cout << (factorial(static_cast<std::uint32_t>(std::stoul(as)), q) ? to_string(q) : "ERR");
        else if (op == "fmt") std::cout << format(a, ",");
        else if (op == "digits") std::cout << digits(a);
        else if (op == "kara") std::cout << (mul_mag(a.mag, b.mag) == mul_schoolbook(a.mag, b.mag) ? "1" : "0");
        else std::cout << "BADOP";
        std::cout << "\n";
    }
}
