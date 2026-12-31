#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t a, b;
    cin >> a >> b;
    int64_t digit = 1;

    for (int64_t factor = a + 1; factor <= min(b, a + 10); factor++) {
        digit = digit * (factor % 10) % 10;
    }

    cout << digit << '\n';
}
