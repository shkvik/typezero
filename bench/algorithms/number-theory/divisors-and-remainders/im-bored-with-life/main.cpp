#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t first, second;
    cin >> first >> second;
    int64_t product = 1;

    for (int64_t factor = 2; factor <= min(first, second); factor++) {
        product *= factor;
    }

    cout << product << '\n';
}
