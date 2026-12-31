#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t length;
    cin >> length;
    int64_t home = 1;
    int64_t away = 0;

    for (int64_t step = 0; step < length; step++) {
        int64_t later = (home + 2 * away) % modulo;
        home = 3 * away % modulo;
        away = later;
    }

    cout << home << '\n';
}
