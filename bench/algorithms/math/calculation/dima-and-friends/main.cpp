#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t friends;
    cin >> friends;
    vector<int64_t> shown = readInts(friends);
    int64_t fingers = accumulate(shown.begin(), shown.end(), 0LL);
    int64_t ways = 0;

    for (int64_t own = 1; own <= 5; own++) {
        if ((fingers + own) % (friends + 1) != 1) {
            ways++;
        }
    }

    cout << ways << '\n';
}
