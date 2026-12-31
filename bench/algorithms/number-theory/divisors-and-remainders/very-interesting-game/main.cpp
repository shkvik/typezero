#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t first, second, modulo;
    cin >> first >> second >> modulo;

    for (int64_t start = 1; start <= min(first, modulo); start++) {
        if ((modulo - start * 1'000'000'000 % modulo) % modulo > second) {
            cout << "1 " << setw(9) << setfill('0') << start << '\n';

            return 0;
        }
    }

    cout << "2\n";
}
