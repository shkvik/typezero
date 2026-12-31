#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t turns;
    cin >> turns;
    set<int64_t> angles = {0};

    for (int64_t own : readInts(turns)) {
        set<int64_t> later;

        for (int64_t angle : angles) {
            later.insert((angle + own) % 360);
            later.insert((angle - own + 360) % 360);
        }

        angles = later;
    }

    cout << (angles.contains(0) ? "YES" : "NO") << '\n';
}
