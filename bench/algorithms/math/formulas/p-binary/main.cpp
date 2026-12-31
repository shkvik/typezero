#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t number, shift;
    cin >> number >> shift;

    for (int64_t count = 1; count <= 100; count++) {
        int64_t rest = number - count * shift;

        if (rest >= count && __builtin_popcountll(rest) <= count) {
            cout << count << '\n';

            return 0;
        }
    }

    cout << "-1\n";
}
