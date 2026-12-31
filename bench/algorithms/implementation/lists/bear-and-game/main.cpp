#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    int64_t last = 0;

    for (int64_t minute : readInts(size)) {
        if (minute - last > 15) {
            break;
        }

        last = minute;
    }

    cout << min<int64_t>(90, last + 15) << '\n';
}
