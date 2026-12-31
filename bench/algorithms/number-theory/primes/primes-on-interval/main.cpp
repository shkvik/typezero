#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t from, to, needed;
    cin >> from >> to >> needed;
    vector<bool> isComposite(to + 1);
    vector<int64_t> sums = {0, 0};

    for (int64_t number = 2; number <= to; number++) {
        sums.push_back(sums.back() + (isComposite[number] ? 0 : 1));

        if (!isComposite[number]) {
            for (int64_t other = number * number; other <= to; other += number) {
                isComposite[other] = true;
            }
        }
    }

    auto isEnough = [&](int64_t length) {
        for (int64_t start = from; start + length - 1 <= to; start++) {
            if (sums[start + length - 1] - sums[start - 1] < needed) {
                return false;
            }
        }

        return true;
    };

    int64_t low = 0;
    int64_t high = to - from + 2;

    while (high - low > 1) {
        int64_t middle = (low + high) / 2;
        (isEnough(middle) ? high : low) = middle;
    }

    cout << (high > to - from + 1 ? -1 : high) << '\n';
}
