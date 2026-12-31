#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t factor, extra, seconds, start;
    cin >> factor >> extra >> seconds >> start;
    int64_t bacteria = 1;
    int64_t skipped = 0;

    while (skipped < seconds && bacteria * factor + extra <= start) {
        bacteria = bacteria * factor + extra;
        skipped++;
    }

    cout << seconds - skipped << '\n';
}
