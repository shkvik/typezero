#include "../../shared/shared.hpp"

using namespace std;

using Couple = array<int64_t, 2>;

vector<Couple> couples(int64_t size) {
    vector<Couple> list(size);

    for (Couple& couple : list) {
        cin >> couple[0] >> couple[1];
    }

    return list;
}

set<int64_t> seen(const Couple& own, const vector<Couple>& others) {
    set<int64_t> found;

    for (const Couple& other : others) {
        bool hasFirst = ranges::count(other, own[0]) > 0;
        bool hasSecond = ranges::count(other, own[1]) > 0;

        if (hasFirst != hasSecond) {
            found.insert(hasFirst ? own[0] : own[1]);
        }
    }

    return found;
}

int main() {
    int64_t n, m;
    cin >> n >> m;
    vector<Couple> first = couples(n);
    vector<Couple> second = couples(m);
    set<int64_t> known;
    bool isClear = true;

    for (const Couple& own : first) {
        set<int64_t> found = seen(own, second);
        isClear &= found.size() <= 1;
        known.insert(found.begin(), found.end());
    }

    for (const Couple& own : second) {
        isClear &= seen(own, first).size() <= 1;
    }

    cout << (known.size() == 1 ? *known.begin() : isClear ? 0 : -1) << '\n';
}
