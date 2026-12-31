#include "../../../shared/series.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int64_t signedBy(int64_t value, int64_t index) {
    return index % 2 == 0 ? value : (modulo - value) % modulo;
}

int main() {
    int64_t length;
    cin >> length;
    int64_t size = bit_ceil(size_t(length) + 4);
    Factorials factorials(size + 4, modulo);
    vector<int64_t> inverses = {1};

    for (int64_t index = 1; index <= size + 4; index++) {
        inverses.push_back(inverses.back() * power(index, modulo - 2, modulo) % modulo);
    }

    Series series(2 * size, modulo);
    vector<int64_t> slope;
    vector<int64_t> log;
    vector<int64_t> bend;
    vector<int64_t> share;

    for (int64_t index = 0; index < size; index++) {
        slope.push_back(modulo - inverses[index + 2]);
        log.push_back(signedBy(factorials.of(index) * inverses[index + 1] % modulo, index));
        bend.push_back(signedBy(factorials.of(index + 1) * inverses[index + 2] % modulo, index + 1));
        share.push_back(signedBy(1, index));
    }

    vector<int64_t> first = series.inverse(slope, size);
    vector<int64_t> grown = series.power(log, -length - 1, size);
    vector<int64_t> second =
        series.product(series.product(grown, series.inverse(bend, size), size), share, size);
    vector<int64_t> scaled(length + 1);
    vector<int64_t> signs(length + 1);

    for (int64_t place = 0; place <= length; place++) {
        int64_t value = first[place + 1] - second[place + 1] - (place == 0 ? 1 : 0);
        scaled[length - place] = (value % modulo + modulo) % modulo * factorials.of(place) % modulo;
        signs[place] = signedBy(inverses[place], place);
    }

    vector<int64_t> moved = series.product(scaled, signs, size);

    for (int64_t place = 0; place < length; place++) {
        cout << moved[length - place] * inverses[place] % modulo * factorials.of(length) % modulo << ' ';
    }
}
