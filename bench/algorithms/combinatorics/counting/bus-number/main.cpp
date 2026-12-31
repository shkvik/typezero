#include "../../../shared/shared.hpp"

using namespace std;

int64_t factorial(int64_t number) {
    int64_t result = 1;

    for (int64_t factor = 2; factor <= number; factor++) {
        result *= factor;
    }

    return result;
}

int64_t orders(const vector<int64_t>& taken) {
    int64_t result = factorial(sumOf(taken));

    for (int64_t own : taken) {
        result /= factorial(own);
    }

    return result;
}

int64_t variants(const array<int64_t, 10>& counts, vector<int64_t>& taken) {
    if (taken.size() == counts.size()) {
        int64_t result = orders(taken);

        if (taken[0] > 0) {
            taken[0]--;
            result -= orders(taken);
            taken[0]++;
        }

        return result;
    }

    int64_t most = counts[taken.size()];
    int64_t total = 0;

    for (int64_t own = min<int64_t>(1, most); own <= most; own++) {
        taken.push_back(own);
        total += variants(counts, taken);
        taken.pop_back();
    }

    return total;
}

int main() {
    string number;
    cin >> number;
    array<int64_t, 10> counts = {};

    for (char digit : number) {
        counts[digit - '0']++;
    }

    vector<int64_t> taken;
    cout << variants(counts, taken) << '\n';
}
