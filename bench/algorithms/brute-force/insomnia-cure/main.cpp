#include "../../shared/shared.hpp"

using namespace std;

int main() {
    vector<int64_t> steps = readInts(4);
    int64_t dragons;
    cin >> dragons;
    int64_t damaged = 0;

    for (int64_t dragon = 1; dragon <= dragons; dragon++) {
        if (ranges::any_of(steps, [&](int64_t step) { return dragon % step == 0; })) {
            damaged++;
        }
    }

    cout << damaged << '\n';
}
