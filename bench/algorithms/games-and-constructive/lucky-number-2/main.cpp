#include "../../shared/shared.hpp"

using namespace std;

string smallest(int64_t a, int64_t b, int64_t c, int64_t d) {
    auto number = [&](const string& start, int64_t fours, int64_t sevens, const string& last) {
        string pairs;

        for (int64_t index = 0; index < c; index++) {
            pairs += "47";
        }

        return start + string(fours, '4') + pairs + string(sevens, '7') + last;
    };

    if (c == d + 1 && a >= c && b >= c) {
        return number("", a - c, b - c, "");
    }
    if (c == d && a > c && b >= c) {
        return number("", a - c - 1, b - c, "4");
    }
    if (c == d && a == c && b > c) {
        return number("7", 0, b - c - 1, "");
    }

    return d == c + 1 && a >= d && b >= d ? number("7", a - d, b - d, "4") : "-1";
}

int main() {
    int64_t a, b, c, d;
    cin >> a >> b >> c >> d;
    cout << smallest(a, b, c, d) << '\n';
}
