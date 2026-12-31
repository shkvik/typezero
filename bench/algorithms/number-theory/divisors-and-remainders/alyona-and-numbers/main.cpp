#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t first, second;
    cin >> first >> second;
    int64_t pairs = 0;

    for (int64_t x = 1; x <= first; x++) {
        pairs += (second + x % 5) / 5;
    }

    cout << pairs << '\n';
}
