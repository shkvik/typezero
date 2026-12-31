#include "../../../shared/shared.hpp"

using namespace std;

// The cost of the numbers in order, the last of them turned around.
int64_t costOf(int64_t size, int64_t start) {
    int64_t sum = 0;
    int64_t most = 0;

    for (int64_t place = 1; place <= size; place++) {
        int64_t product = place * (place < start ? place : size + start - place);
        sum += product;
        most = max(most, product);
    }

    return sum - most;
}

int main() {
    int64_t tests;
    cin >> tests;

    while (tests-- > 0) {
        int64_t size;
        cin >> size;
        int64_t best = 0;

        for (int64_t start = 1; start <= size; start++) {
            best = max(best, costOf(size, start));
        }

        cout << best << '\n';
    }
}
