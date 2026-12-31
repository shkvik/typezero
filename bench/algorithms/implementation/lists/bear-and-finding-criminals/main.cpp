#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t cities, home;
    cin >> cities >> home;
    vector<int64_t> criminals = readInts(cities);
    int64_t caught = criminals[home - 1];

    for (int64_t distance = 1; distance < cities; distance++) {
        int64_t left = home - 1 - distance;
        int64_t right = home - 1 + distance;
        int64_t count = at(criminals, left) + at(criminals, right);
        bool isPaired = left >= 0 && right < cities;

        if (!isPaired || count == 2) {
            caught += count;
        }
    }

    cout << caught << '\n';
}
