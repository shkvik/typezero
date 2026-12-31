#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t last;
    cin >> last;
    vector<int64_t> largest(last + 1);

    for (int64_t factor = 2; factor <= last; factor++) {
        if (largest[factor] == 0) {
            for (int64_t multiple = 2 * factor; multiple <= last; multiple += factor) {
                largest[multiple] = factor;
            }
        }
    }

    int64_t best = last;

    for (int64_t middle = last - largest[last] + 1; middle <= last; middle++) {
        if (largest[middle] > 0) {
            best = min(best, middle - largest[middle] + 1);
        }
    }

    cout << best << '\n';
}
