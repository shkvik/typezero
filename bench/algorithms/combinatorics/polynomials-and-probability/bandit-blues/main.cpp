#include "../../../shared/series.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

// The product of x + number for all the numbers of a range.
vector<int64_t> rising(const Series& series, int64_t from, int64_t to) {
    if (from > to) {
        return {1};
    }
    if (from == to) {
        return {from, 1};
    }

    int64_t middle = (from + to) / 2;
    size_t size = bit_ceil(size_t(to - from + 2));

    return series.product(rising(series, from, middle), rising(series, middle + 1, to), size);
}

int main() {
    int64_t bags, front, back;
    cin >> bags >> front >> back;
    int64_t picks = front + back - 2;

    if (front == 0 || back == 0 || picks > bags - 1) {
        cout << "0\n";

        return 0;
    }

    Series series(2 * bit_ceil(size_t(bags) + 1), modulo);
    int64_t cycles = rising(series, 0, bags - 2)[picks];
    cout << cycles * Factorials(picks, modulo).choose(picks, front - 1) % modulo << '\n';
}
