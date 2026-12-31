#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t rest;
    cin >> rest;
    int64_t product = 1;
    vector<int64_t> counts;

    for (int64_t factor = 2; factor <= rest; factor++) {
        int64_t count = 0;

        while (rest % factor == 0) {
            rest /= factor;
            count++;
        }
        if (count > 0) {
            product *= factor;
            counts.push_back(count);
        }
    }

    int64_t steps = 0;
    int64_t whole = 1;

    while (ranges::any_of(counts, [&](int64_t count) { return count > whole; })) {
        whole *= 2;
        steps++;
    }
    if (ranges::any_of(counts, [&](int64_t count) { return count < whole; })) {
        steps++;
    }

    cout << product << ' ' << steps << '\n';
}
