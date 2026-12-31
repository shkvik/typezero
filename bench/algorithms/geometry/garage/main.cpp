#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t wanted;
    cin >> wanted;
    int64_t low = 2;
    int64_t high = 2'000'000'000;

    while (high - low > 1) {
        int64_t middle = (low + high) / 2;
        ((middle + 1) / 2 - 1 + max<int64_t>(0, middle / 4 - 1) >= wanted ? high : low) = middle;
    }

    cout << high << '\n';
}
