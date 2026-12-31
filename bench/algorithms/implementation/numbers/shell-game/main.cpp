#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t moves, shell;
    cin >> moves >> shell;

    for (int64_t step = moves % 6; step > 0; step--) {
        int64_t left = 1 - step % 2;

        if (shell == left) {
            shell = left + 1;
        } else if (shell == left + 1) {
            shell = left;
        }
    }

    cout << shell << '\n';
}
