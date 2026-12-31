#include "../../../shared/shared.hpp"

using namespace std;

constexpr int digits = 52;

// A number of up to 52 decimal digits, the highest one first.
using Number = array<int8_t, digits>;

Number minusOther(Number one, const Number& other) {
    int borrow = 0;

    for (int place = digits - 1; place >= 0; place--) {
        int value = one[place] - other[place] - borrow;
        borrow = value < 0 ? 1 : 0;
        one[place] = value + 10 * borrow;
    }

    return one;
}

// The fewest ones for a number, if the numbers of ones are not longer than so many digits.
int64_t ones(const Number& number, int size, map<pair<int, Number>, int64_t>& known) {
    if (size == 1) {
        return number[digits - 2] * 10 + number[digits - 1];
    }

    auto ready = known.find({size, number});

    if (ready != known.end()) {
        return ready->second;
    }

    Number unit = {};
    fill(unit.end() - size, unit.end(), 1);
    Number rest = number;
    int64_t times = 0;

    while (rest >= unit) {
        rest = minusOther(rest, unit);
        times++;
    }

    int64_t under = times * size + ones(rest, size - 1, known);
    int64_t over = (times + 1) * size + ones(minusOther(unit, rest), size - 1, known);

    return known[{size, number}] = min(under, over);
}

int main() {
    string text;
    cin >> text;
    Number number = {};

    for (size_t place = 0; place < text.size(); place++) {
        number[digits - text.size() + place] = text[place] - '0';
    }

    map<pair<int, Number>, int64_t> known;
    cout << ones(number, digits - 1, known) << '\n';
}
