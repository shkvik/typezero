#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t first, second;
    cin >> first >> second;
    int64_t pairs = 0;

    for (int64_t a = 0; a * a <= first; a++) {
        int64_t b = first - a * a;

        if (a + b * b == second) {
            pairs++;
        }
    }

    cout << pairs << '\n';
}
