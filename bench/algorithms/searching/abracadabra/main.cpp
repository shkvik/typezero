#include "../../shared/shared.hpp"

using namespace std;

struct Piece {
    int64_t from;
    int64_t to;

    int64_t size() const {
        return to - from + 1;
    }

    vector<Piece> halves(int64_t middle) const {
        vector<Piece> parts;

        if (from < middle) {
            parts.push_back({from, min(to, middle - 1)});
        }
        if (to > middle) {
            parts.push_back({max(from, middle + 1) - middle, to - middle});
        }

        return parts;
    }

    bool isWhole(int64_t last) const {
        return from == 1 && to == last;
    }
};

int64_t longest(const Piece& first, const Piece& second, int64_t level) {
    int64_t middle = 1LL << (level - 1);

    if (first.isWhole(2 * middle - 1)) {
        return second.size();
    }
    if (second.isWhole(2 * middle - 1)) {
        return first.size();
    }

    int64_t best = max<int64_t>(0, min(first.to, second.to) - max(first.from, second.from) + 1);

    if (level == 1) {
        return best;
    }

    for (const Piece& one : first.halves(middle)) {
        for (const Piece& other : second.halves(middle)) {
            if (min(one.size(), other.size()) > best) {
                best = max(best, longest(one, other, level - 1));
            }
        }
    }

    return best;
}

int main() {
    Piece first, second;
    cin >> first.from >> first.to >> second.from >> second.to;
    cout << longest(first, second, 30) << '\n';
}
