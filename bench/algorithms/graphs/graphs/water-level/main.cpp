#include "../../../shared/shared.hpp"

using namespace std;

bool canKeep(int64_t water, int64_t room, int64_t days, int64_t used, int64_t added) {
    if (used > added) {
        if (water + added > room) {
            water -= used;
            days--;
        }

        return water >= 0 && water / (used - added) >= days;
    }

    vector<bool> seen(used);

    while (true) {
        days -= water / used;
        water %= used;

        if (days <= 0 || seen[water]) {
            return true;
        }
        if (water + added > room) {
            return false;
        }

        seen[water] = true;
        water += added;
    }
}

int main() {
    int64_t start, low, high, time, used, added;
    cin >> start >> low >> high >> time >> used >> added;
    cout << (canKeep(start - low, high - low, time, used, added) ? "Yes" : "No") << '\n';
}
