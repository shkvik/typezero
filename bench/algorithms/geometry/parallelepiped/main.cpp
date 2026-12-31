#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t first, second, third;
    cin >> first >> second >> third;
    int64_t a = 1;

    while (first % a != 0 || second % a != 0 || first / a * (second / a) != third) {
        a++;
    }

    cout << 4 * (a + first / a + second / a) << '\n';
}
