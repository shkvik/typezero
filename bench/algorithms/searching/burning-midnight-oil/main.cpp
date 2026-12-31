#include "../../shared/shared.hpp"

using namespace std;

int64_t written(int64_t start, int64_t factor) {
    int64_t sum = 0;

    for (int64_t own = start; own > 0; own /= factor) {
        sum += own;
    }

    return sum;
}

int main() {
    int64_t lines, factor;
    cin >> lines >> factor;
    int64_t low = 0;
    int64_t high = lines;

    while (high - low > 1) {
        int64_t middle = (low + high) / 2;
        (written(middle, factor) >= lines ? high : low) = middle;
    }

    cout << high << '\n';
}
