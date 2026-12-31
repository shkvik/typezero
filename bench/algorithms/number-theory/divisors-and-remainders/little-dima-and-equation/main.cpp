#include "../../../shared/shared.hpp"

using namespace std;

int64_t digitSum(int64_t value) {
    int64_t sum = 0;

    for (; value > 0; value /= 10) {
        sum += value % 10;
    }

    return sum;
}

int main() {
    int64_t a, b, c;
    cin >> a >> b >> c;
    vector<int64_t> found;

    for (int64_t sum = 1; sum <= 81; sum++) {
        int64_t value = b;

        for (int64_t step = 0; step < a; step++) {
            value *= sum;
        }

        value += c;

        if (value > 0 && value < 1'000'000'000 && digitSum(value) == sum) {
            found.push_back(value);
        }
    }

    ranges::sort(found);
    cout << found.size() << '\n';

    for (int64_t value : found) {
        cout << value << ' ';
    }
}
