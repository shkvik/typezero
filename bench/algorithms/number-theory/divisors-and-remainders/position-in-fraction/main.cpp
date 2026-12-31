#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t rest, under, wanted;
    cin >> rest >> under >> wanted;

    for (int64_t place = 1; place <= under; place++) {
        if (rest * 10 / under == wanted) {
            cout << place << '\n';

            return 0;
        }

        rest = rest * 10 % under;
    }

    cout << "-1\n";
}
