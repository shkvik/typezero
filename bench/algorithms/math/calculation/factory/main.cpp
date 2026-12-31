#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t details, modulo;
    cin >> details >> modulo;

    for (int64_t day = 0; day < modulo; day++) {
        details = 2 * details % modulo;
    }

    cout << (details == 0 ? "Yes" : "No") << '\n';
}
