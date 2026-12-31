#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t last, degree;
    cin >> last >> degree;
    int64_t size = degree + 2;
    vector<int64_t> smallest(size + 1);
    vector<int64_t> powers(size + 1);
    powers[1] = 1;

    for (int64_t number = 2; number <= size; number++) {
        if (smallest[number] != 0) {
            int64_t factor = smallest[number];
            powers[number] = powers[factor] * powers[number / factor] % modulo;
            continue;
        }

        powers[number] = power(number, degree, modulo);

        for (int64_t multiple = number; multiple <= size; multiple += number) {
            if (smallest[multiple] == 0) {
                smallest[multiple] = number;
            }
        }
    }

    vector<int64_t> sums(size + 1);

    for (int64_t number = 1; number <= size; number++) {
        sums[number] = (sums[number - 1] + powers[number]) % modulo;
    }
    if (last <= size) {
        cout << sums[last] << '\n';

        return 0;
    }

    Factorials factorials(size, modulo);
    int64_t product = 1;

    for (int64_t number = 0; number <= size; number++) {
        product = product * (last - number) % modulo;
    }

    int64_t answer = 0;

    for (int64_t index = 1; index <= size; index++) {
        int64_t under = factorials.of(index) * factorials.of(size - index) % modulo;
        int64_t near = under * (last - index) % modulo;
        int64_t share = sums[index] * power(near, modulo - 2, modulo) % modulo;
        answer += (size - index) % 2 == 0 ? share : modulo - share;
    }

    cout << answer % modulo * product % modulo << '\n';
}
