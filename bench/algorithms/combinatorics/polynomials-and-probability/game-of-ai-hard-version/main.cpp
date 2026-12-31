#include "../../../shared/series.hpp"

using namespace std;

// The power of the equation and its slope, both in the place of a series.
struct Parts {
    vector<int64_t> power;
    vector<int64_t> slope;
};

Parts partsOf(const Series& series, const vector<int64_t>& root, size_t size) {
    vector<int64_t> grown = series.exponent(root, size);
    vector<int64_t> inner = series.product(root, grown, size);
    vector<int64_t> rest = series.fromOne(inner);
    vector<int64_t> share = series.inverse(rest, size);
    vector<int64_t> whole = series.product(series.product(root, inner, size), share, size);
    vector<int64_t> wide = series.product(root, series.sum(grown, inner), size);
    vector<int64_t> first = series.product(inner, rest, size);
    vector<int64_t> both = series.product(series.sum(first, wide), share, size);

    return {series.exponent(whole, size), series.product(both, share, size)};
}

vector<int64_t> shifted(vector<int64_t> values) {
    values.insert(values.begin(), 0);
    values.pop_back();

    return values;
}

vector<int64_t> answers(size_t most, int64_t modulo) {
    size_t size = bit_ceil(most + 1);
    Series series(2 * size, modulo);
    vector<int64_t> root = {0, 1};

    while (root.size() < size) {
        size_t longer = 2 * root.size();
        root.resize(longer);
        Parts parts = partsOf(series, root, longer);
        vector<int64_t> gap = shifted(parts.power);
        vector<int64_t> bend = series.fromOne(series.product(gap, parts.slope, longer));

        for (size_t index = 0; index < longer; index++) {
            gap[index] = (gap[index] - root[index] + modulo) % modulo;
        }

        root = series.sum(root, series.product(gap, series.inverse(bend, longer), longer));
    }

    Parts parts = partsOf(series, root, size);
    vector<int64_t> under = series.fromOne(series.product(shifted(parts.power), parts.slope, size));

    return series.inverse(series.product(parts.power, under, size), size);
}

int main() {
    int64_t most, modulo;
    cin >> most >> modulo;
    vector<int64_t> found = answers(max<int64_t>(2, most), modulo);
    int64_t factorial = 1;

    for (int64_t index = 1; index <= most; index++) {
        factorial = factorial * index % modulo;
        cout << factorial * found[index] % modulo << '\n';
    }
}
