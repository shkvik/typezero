#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t games;
    cin >> games;
    int64_t watching = 3;

    for (int64_t winner : readInts(games)) {
        if (winner == watching) {
            cout << "NO\n";

            return 0;
        }

        watching = 6 - winner - watching;
    }

    cout << "YES\n";
}
