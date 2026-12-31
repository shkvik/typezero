#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t farAway = 1'000'000;

int64_t pairsIn(int64_t members) {
    return members * (members - 1) / 2;
}

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> shields;

    for (int64_t index = 0; index < size; index++) {
        int64_t own;
        cin >> own;

        if (own == 1) {
            shields.push_back(index);
        }
    }

    int64_t most = pairsIn(size);
    // The pairs without a shield between them by the first free place and the moves that are used.
    vector<vector<int64_t>> open(size + 1, vector<int64_t>(most + 1, farAway));
    open[0][0] = 0;

    for (size_t index = 0; index < shields.size(); index++) {
        vector<vector<int64_t>> later(size + 1, vector<int64_t>(most + 1, farAway));

        for (int64_t before = index; before <= size; before++) {
            for (int64_t place = before; place < size; place++) {
                int64_t cost = abs(place - shields[index]);
                int64_t gap = pairsIn(place - before);

                for (int64_t spent = cost; spent <= most; spent++) {
                    later[place + 1][spent] = min(later[place + 1][spent], open[before][spent - cost] + gap);
                }
            }
        }

        open = later;
    }

    int64_t all = pairsIn(size - int64_t(shields.size()));
    int64_t best = farAway;

    for (int64_t spent = 0; spent <= most; spent++) {
        for (int64_t last = 0; last <= size; last++) {
            best = min(best, open[last][spent] + pairsIn(size - last));
        }

        cout << all - best << ' ';
    }
}
