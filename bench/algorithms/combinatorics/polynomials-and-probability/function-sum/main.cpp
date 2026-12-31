#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

struct Counting {
    int64_t size;
    int64_t limit;
    Factorials factorials;

    vector<int64_t> powers(int64_t value) const {
        int64_t near = (value % modulo + modulo) % modulo;
        vector<int64_t> result = {1};

        for (int64_t index = 0; index < size; index++) {
            result.push_back(result.back() * near % modulo);
        }

        return result;
    }

    vector<int64_t> shares(int64_t all, const vector<int64_t>& taken, const vector<int64_t>& rest) const {
        vector<int64_t> result(all + 1);

        for (int64_t own = 0; own <= all; own++) {
            result[own] = factorials.choose(all, own) * taken[own] % modulo * rest[all - own] % modulo;
        }

        return result;
    }

    // The arrays where a place with the value is good, times the value.
    int64_t good(int64_t value) const {
        vector<int64_t> smaller = powers(value - 1);
        vector<int64_t> larger = powers(limit - value);
        vector<int64_t> most = powers(value);
        vector<int64_t> least = powers(limit - value + 1);
        int64_t total = 0;

        for (int64_t place = 1; place <= size; place++) {
            vector<int64_t> lower = shares(place - 1, smaller, least);
            vector<int64_t> upper = shares(size - place, larger, most);
            int64_t before = 0;

            for (size_t own = 0; own < upper.size(); own++) {
                total = (total + before * upper[own]) % modulo;
                before = (before + at(lower, own)) % modulo;
            }
        }

        return total * value % modulo;
    }
};

int main() {
    int64_t size, limit;
    cin >> size >> limit;
    Counting counting = {size, limit, Factorials(size, modulo)};
    vector<int64_t> sums = {0};

    for (int64_t value = 1; value <= size + 2; value++) {
        sums.push_back((sums.back() + counting.good(value)) % modulo);
    }
    if (limit < ssize(sums)) {
        cout << sums[limit] << '\n';

        return 0;
    }

    // The sum is a polynomial of the limit, so its values in small places are enough.
    int64_t result = 0;

    for (int64_t index = 0; index < ssize(sums); index++) {
        int64_t above = sums[index];
        int64_t below = 1;

        for (int64_t other = 0; other < ssize(sums); other++) {
            if (other != index) {
                above = above * (limit - other) % modulo;
                below = below * (index - other + modulo) % modulo;
            }
        }

        result = (result + above * power(below, modulo - 2, modulo)) % modulo;
    }

    cout << result << '\n';
}
