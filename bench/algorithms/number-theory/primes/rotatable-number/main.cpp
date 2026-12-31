#include "../../../shared/shared.hpp"

using namespace std;

vector<int64_t> factors(int64_t value) {
    vector<int64_t> result;
    int64_t left = value;

    for (int64_t factor = 2; factor * factor <= left; factor++) {
        if (left % factor == 0) {
            result.push_back(factor);
        }

        while (left % factor == 0) {
            left /= factor;
        }
    }
    if (left > 1) {
        result.push_back(left);
    }

    return result;
}

int main() {
    int64_t length, limit;
    cin >> length >> limit;
    int64_t prime = length + 1;

    if (factors(prime)[0] == prime) {
        vector<int64_t> parts = factors(length);

        for (int64_t base = limit - 1; base > 1; base--) {
            auto isLong = [&](int64_t part) {
                return power(base, length / part, prime) != 1;
            };

            if (base % prime != 0 && ranges::all_of(parts, isLong)) {
                cout << base << '\n';

                return 0;
            }
        }
    }

    cout << "-1\n";
}
