#include "../../../shared/series.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t length, limit;
    cin >> length >> limit;
    size_t size = bit_ceil(size_t(length) + 2);
    vector<int64_t> under = {1, (modulo - (limit + 1) / 2 % modulo) % modulo};

    for (int64_t degree = 0; degree + 2 <= length; degree++) {
        int64_t all = (limit + degree) / 2;
        int64_t top = (all + 1) % modulo * ((all - degree) % modulo + modulo) % modulo;
        int64_t share = top * power((degree + 1) * (degree + 2), modulo - 2, modulo) % modulo;
        under.push_back((modulo - under[degree]) * share % modulo);
    }

    vector<int64_t> over;

    for (size_t degree = 0; degree < under.size(); degree++) {
        over.push_back((modulo - under[degree]) * int64_t(degree) % modulo);
    }

    Series series(2 * size, modulo);
    cout << series.product(over, series.inverse(under, size), size)[length] << '\n';
}
