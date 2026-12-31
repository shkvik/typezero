#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t first, second, x, y;
    cin >> first >> second >> x >> y;
    int64_t low = 0;
    int64_t high = 4'000'000'000;

    while (high - low > 1) {
        int64_t middle = (low + high) / 2;
        bool isOwn = middle - middle / x >= first && middle - middle / y >= second;
        (isOwn && middle - middle / (x * y) >= first + second ? high : low) = middle;
    }

    cout << high << '\n';
}
