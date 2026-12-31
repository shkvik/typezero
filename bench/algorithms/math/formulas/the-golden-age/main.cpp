#include "../../../shared/shared.hpp"

using namespace std;

vector<int64_t> powersOf(int64_t base, int64_t high) {
    vector<int64_t> list = {1};

    while (list.back() <= high / base) {
        list.push_back(list.back() * base);
    }

    return list;
}

int main() {
    int64_t x, y, low, high;
    cin >> x >> y >> low >> high;
    vector<int64_t> unlucky = {low - 1, high + 1};

    for (int64_t first : powersOf(x, high)) {
        for (int64_t second : powersOf(y, high)) {
            int64_t year = first + second;

            if (year >= low && year <= high) {
                unlucky.push_back(year);
            }
        }
    }

    sort(unlucky.begin(), unlucky.end());
    int64_t best = 0;

    for (size_t index = 1; index < unlucky.size(); index++) {
        best = max(best, unlucky[index] - unlucky[index - 1] - 1);
    }

    cout << best << '\n';
}
