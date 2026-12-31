#include "../../../shared/shared.hpp"

using namespace std;

struct Search {
    vector<int64_t> near;
    int64_t letters;
    // The vertices that stand at the same distance from the ends of the path.
    vector<pair<int64_t, int64_t>> pairs = {};
    unordered_set<int64_t> good = {};
    int64_t total = 0;

    bool linked(int64_t one, int64_t other) const {
        return (near[one] >> other & 1) == 1;
    }

    void split(int64_t free) {
        if (free == 0) {
            if (isWalkable()) {
                merge(0, 0, 0, 1);
            }

            return;
        }

        int64_t first = countr_zero(static_cast<uint64_t>(free));

        for (int64_t second = first + 1; second < ssize(near); second++) {
            if ((free >> second & 1) == 1) {
                pairs.push_back({first, second});
                split(free ^ 1ll << first ^ 1ll << second);
                pairs.pop_back();
            }
        }
    }

    // The pairs that can stand next to this one.
    int64_t links(int64_t own) const {
        int64_t result = 0;

        for (size_t index = 0; index < pairs.size(); index++) {
            bool straight = linked(pairs[own].first, pairs[index].first) &&
                            linked(pairs[own].second, pairs[index].second);
            bool across = linked(pairs[own].first, pairs[index].second) &&
                          linked(pairs[own].second, pairs[index].first);
            if (straight || across) {
                result |= 1 << index;
            }
        }

        return result;
    }

    bool isWalkable() const {
        int64_t size = ssize(pairs);
        int64_t all = 1 << size;
        vector<int64_t> ends(all);
        vector<int64_t> near;

        for (int64_t index = 0; index < size; index++) {
            near.push_back(links(index));

            if (linked(pairs[index].first, pairs[index].second)) {
                ends[1 << index] = 1 << index;
            }
        }

        for (int64_t mask = 1; mask < all; mask++) {
            int64_t later = 0;

            for (int64_t index = 0; index < size; index++) {
                if ((ends[mask] >> index & 1) == 1) {
                    later |= near[index];
                }
            }

            for (int64_t index = 0; index < size; index++) {
                if (((later & ~mask) >> index & 1) == 1) {
                    ends[mask | 1 << index] |= 1 << index;
                }
            }
        }

        return ends[all - 1] != 0;
    }

    // Gives letters to the pairs: some of the known ones or a new one.
    void merge(size_t index, int64_t classes, int64_t code, int64_t ways) {
        if (index == pairs.size()) {
            if (good.insert(code).second) {
                total += ways;
            }

            return;
        }

        auto [first, second] = pairs[index];

        for (int64_t kind = 0; kind <= classes; kind++) {
            int64_t later = code | kind << (3 * first) | kind << (3 * second);

            if (kind < classes) {
                merge(index + 1, classes, later, ways);
            } else if (classes < letters) {
                merge(index + 1, classes + 1, later, ways * (letters - classes));
            }
        }
    }
};

int main() {
    int64_t size, edges, letters;
    cin >> size >> edges >> letters;
    Search search{vector<int64_t>(size), letters};

    for (int64_t edge = 0; edge < edges; edge++) {
        int64_t from, to;
        cin >> from >> to;
        search.near[from - 1] |= 1 << (to - 1);
        search.near[to - 1] |= 1 << (from - 1);
    }

    search.split((1 << size) - 1);
    cout << search.total << '\n';
}
