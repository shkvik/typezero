#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t limit = 1'000'000;

int64_t reversed(int64_t value) {
    int64_t result = 0;

    for (int64_t left = value; left > 0; left /= 10) {
        result = result * 10 + left % 10;
    }

    return result;
}

int main() {
    vector<bool> isComposite(limit);
    isComposite[1] = true;

    for (int64_t prime = 2; prime * prime < limit; prime++) {
        if (isComposite[prime]) {
            continue;
        }

        for (int64_t place = prime * prime; place < limit; place += prime) {
            isComposite[place] = true;
        }
    }

    int64_t left;
    cin >> left;
    int64_t value = 1;

    while (left > 0) {
        value++;
        int64_t other = reversed(value);

        if (!isComposite[value] && other != value && !isComposite[other]) {
            left--;
        }
    }

    cout << value << '\n';
}
