#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> home(size);
    vector<int64_t> guest(size);

    for (int64_t team = 0; team < size; team++) {
        cin >> home[team] >> guest[team];
    }

    int64_t games = 0;

    for (int64_t own : home) {
        games += count(guest.begin(), guest.end(), own);
    }

    cout << games << '\n';
}
