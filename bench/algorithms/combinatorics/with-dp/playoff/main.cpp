#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t phases;
    string winners;
    cin >> phases >> winners;
    int64_t high = ranges::count(winners, '1');
    int64_t last = (1 << phases) - (1 << (phases - high)) + 1;

    for (int64_t skill = 1 << high; skill <= last; skill++) {
        cout << skill << ' ';
    }
}
