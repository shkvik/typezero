#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, grains;
    cin >> size >> grains;

    if (size <= grains) {
        cout << size << '\n';

        return 0;
    }

    int64_t low = 0;
    int64_t high = 2'000'000'000;

    while (high - low > 1) {
        int64_t middle = (low + high) / 2;
        (middle * (middle + 1) / 2 >= size - grains ? high : low) = middle;
    }

    cout << grains + high << '\n';
}
