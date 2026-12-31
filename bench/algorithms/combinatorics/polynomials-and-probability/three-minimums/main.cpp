#include "../../../shared/series.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int64_t inverseOf(int64_t value) {
    return power(value, modulo - 2, modulo);
}

struct Solver {
    int64_t size;
    int64_t limit;
    // The signs between the neighbours, from the first place on.
    string signs;
    Factorials factorials;
    vector<int64_t> shares = {1};

    Solver(int64_t size, int64_t limit, const string& signs)
        : size(size), limit(limit), signs(" " + signs), factorials(size + 1, modulo) {
        for (int64_t index = 1; index <= size + 1; index++) {
            shares.push_back(shares.back() * inverseOf(index) % modulo);
        }
    }

    bool isFree(int64_t place, char sign) const {
        return place < 1 || place > limit || signs[place] == sign;
    }

    // The orders of a part that begins at a place and has only one top, by the length.
    vector<int64_t> hills(int64_t from) const {
        int64_t peak = from;

        while (peak <= limit && signs[peak] == '<') {
            peak++;
        }

        int64_t last = peak;

        while (last <= limit && signs[last] == '>') {
            last++;
        }

        int64_t rise = peak - from;
        vector<int64_t> counts = {1};
        int64_t sum = 1;

        for (int64_t place = from; place <= size; place++) {
            int64_t steps = place - from;

            if (steps <= rise) {
                counts.push_back(1);
            } else if (peak > limit) {
                sum = (2 * sum + factorials.choose(steps - 1, rise - 1)) % modulo;
                counts.push_back(sum);
            } else {
                counts.push_back(min(place - 1, limit) >= last ? 0 : factorials.choose(steps, rise));
            }
        }

        return counts;
    }

    int64_t permutations() const {
        int64_t whole = bit_ceil(size_t(size) + 2);
        int64_t least = limit + 1;
        Series series(2 * whole, modulo);
        vector<int64_t> both = {0, 1};
        int64_t two = 1;

        for (int64_t index = 1; index < size; index++) {
            both.push_back(two * shares[index + 1] % modulo);
            two = two * 2 % modulo;
        }

        vector<int64_t> single = series.exponent(both, whole);
        vector<vector<int64_t>> inner;

        for (int64_t place = 0; place <= least; place++) {
            inner.push_back(hills(place + 1));
        }

        auto weight = [&](int64_t place, int64_t length) {
            return inner[place][length] * shares[length] % modulo;
        };

        vector<int64_t> known(least + 1);
        known[0] = 1;

        for (int64_t last = 1; last <= min(least, size); last++) {
            int64_t sum = 0;

            for (int64_t place = 1; place <= last; place++) {
                if (isFree(place - 1, '>') && (place == last || isFree(place, '<'))) {
                    sum = (sum + known[place - 1] * weight(place, last - place)) % modulo;
                }
            }

            known[last] = sum * inverseOf(last) % modulo;
        }

        vector<int64_t> later(size + 1);
        later[limit] = known[least] * least % modulo;

        for (int64_t place = 1; place <= least; place++) {
            if (!isFree(place - 1, '>') || !isFree(place, '<')) {
                continue;
            }

            for (int64_t last = least + 1; last <= size; last++) {
                later[last - 1] = (later[last - 1] + known[place - 1] * weight(place, last - place)) % modulo;
            }
        }

        vector<int64_t> share = series.product(later, series.inverse(single, whole), whole);
        vector<int64_t> grown = {0};

        for (int64_t index = 1; index <= size; index++) {
            grown.push_back(share[index - 1] * inverseOf(index) % modulo);
        }

        vector<int64_t> before = series.product(single, grown, whole);
        copy(known.begin(), known.begin() + least, before.begin());
        vector<int64_t> after(size + 1);

        for (int64_t place = limit; place <= size; place++) {
            after[place] = single[size - place];
        }

        for (int64_t place = limit - 1; place >= 1; place--) {
            int64_t sum = 0;

            for (int64_t later = place + 1; later <= size; later++) {
                if ((later == place + 1 || isFree(later - 1, '>')) && isFree(later, '<')) {
                    sum = (sum + weight(place, later - place - 1) * after[later]) % modulo;
                }
            }

            after[place] = sum * inverseOf(size - place) % modulo;
        }

        int64_t total = 0;

        for (int64_t place = 1; place <= size; place++) {
            if (isFree(place - 1, '>') && (place == size || isFree(place, '<'))) {
                total = (total + before[place - 1] * after[place]) % modulo;
            }
        }

        return total * factorials.of(size - 1) % modulo;
    }
};

int main() {
    int64_t size, limit;
    string signs;
    cin >> size >> limit >> signs;
    cout << Solver(size, limit, signs).permutations() << '\n';
}
