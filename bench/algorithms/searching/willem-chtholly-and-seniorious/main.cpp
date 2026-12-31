#include "../../shared/shared.hpp"

using namespace std;

struct Part {
    int64_t from;
    int64_t value;
};

// Parts of equal values; the last one has the end of the row.
class Talismans {
    vector<Part> parts;

    int64_t lengthOf(size_t index) const {
        return parts[index + 1].from - parts[index].from;
    }

public:
    explicit Talismans(vector<Part> parts) : parts(move(parts)) {}

    size_t split(int64_t place) {
        auto after = ranges::upper_bound(parts, place, {}, &Part::from);
        size_t index = after - parts.begin();
        Part own = parts[index - 1];

        if (own.from == place) {
            return index - 1;
        }

        parts.insert(after, {place, own.value});

        return index;
    }

    void grow(size_t from, size_t to, int64_t step) {
        for (size_t index = from; index < to; index++) {
            parts[index].value += step;
        }
    }

    void assign(size_t from, size_t to, int64_t value) {
        parts[from].value = value;
        parts.erase(parts.begin() + from + 1, parts.begin() + to);
    }

    int64_t smallest(size_t from, size_t to, int64_t rank) const {
        vector<pair<int64_t, int64_t>> found;

        for (size_t index = from; index < to; index++) {
            found.emplace_back(parts[index].value, lengthOf(index));
        }

        sort(found.begin(), found.end());

        for (auto [value, length] : found) {
            rank -= length;

            if (rank <= 0) {
                return value;
            }
        }

        return 0;
    }

    int64_t sum(size_t from, size_t to, int64_t exponent, int64_t modulo) const {
        int64_t total = 0;

        for (size_t index = from; index < to; index++) {
            int64_t own = power(parts[index].value % modulo, exponent, modulo);
            total = (total + own * lengthOf(index)) % modulo;
        }

        return total;
    }
};

int main() {
    int64_t size, operations, state, most;
    cin >> size >> operations >> state >> most;
    auto draw = [&](int64_t limit) {
        int64_t value = exchange(state, (state * 7 + 13) % 1'000'000'007);

        return value % limit + 1;
    };

    vector<Part> parts;

    for (int64_t place = 1; place <= size; place++) {
        parts.push_back({place, draw(most)});
    }

    parts.push_back({size + 1, 0});
    Talismans talismans(parts);

    for (int64_t step = 0; step < operations; step++) {
        int64_t kind = draw(4);
        int64_t left = draw(size);
        int64_t right = draw(size);

        if (left > right) {
            swap(left, right);
        }

        int64_t x = draw(kind == 3 ? right - left + 1 : most);
        int64_t y = kind == 4 ? draw(most) : 1;
        size_t from = talismans.split(left);
        size_t to = talismans.split(right + 1);

        if (kind == 1) {
            talismans.grow(from, to, x);
        } else if (kind == 2) {
            talismans.assign(from, to, x);
        } else if (kind == 3) {
            cout << talismans.smallest(from, to, x) << '\n';
        } else {
            cout << talismans.sum(from, to, x, y) << '\n';
        }
    }
}
