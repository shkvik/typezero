#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

// The product of polynomials where x^split = x^(split - 1) + 1.
vector<int64_t> product(const vector<int64_t>& one, const vector<int64_t>& other) {
    size_t split = one.size();
    vector<int64_t> wide(2 * split);

    for (size_t i = 0; i < split; i++) {
        for (size_t j = 0; j < split; j++) {
            wide[i + j] = (wide[i + j] + one[i] * other[j]) % modulo;
        }
    }

    for (size_t degree = 2 * split - 1; degree >= split; degree--) {
        wide[degree - 1] = (wide[degree - 1] + wide[degree]) % modulo;
        wide[degree - split] = (wide[degree - split] + wide[degree]) % modulo;
    }

    wide.resize(split);

    return wide;
}

int main() {
    int64_t space, split;
    cin >> space >> split;
    vector<int64_t> square(split);
    vector<int64_t> result(split);
    square[1] = 1;
    result[0] = 1;

    for (int64_t rest = space; rest > 0; rest /= 2) {
        if (rest % 2 == 1) {
            result = product(result, square);
        }

        square = product(square, square);
    }

    cout << sumOf(result) % modulo << '\n';
}
