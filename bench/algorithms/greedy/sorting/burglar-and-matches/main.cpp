#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t left, size;
    cin >> left >> size;
    vector<pair<int64_t, int64_t>> containers(size);

    for (auto& [matches, boxes] : containers) {
        cin >> boxes >> matches;
    }

    sort(containers.rbegin(), containers.rend());
    int64_t sum = 0;

    for (auto [matches, boxes] : containers) {
        int64_t taken = min(left, boxes);
        left -= taken;
        sum += taken * matches;
    }

    cout << sum << '\n';
}
