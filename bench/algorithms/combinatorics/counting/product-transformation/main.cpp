#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, steps, base, modulo;
    cin >> size >> steps >> base >> modulo;
    vector<int64_t> powers = {1};

    for (int64_t value = base % modulo; value != 1; value = value * base % modulo) {
        powers.push_back(value);
    }

    int64_t order = powers.size();
    vector<int64_t> inverses = {0, 1};

    for (int64_t index = 2; index <= size; index++) {
        inverses.push_back((order - order / index) * inverses[order % index] % order);
    }

    vector<int64_t> result(size);
    int64_t choose = 1;
    int64_t exponent = 0;

    for (int64_t index = 0; index < size; index++) {
        exponent = (exponent + choose) % order;
        result[size - 1 - index] = powers[exponent];
        choose = choose * max<int64_t>(0, steps - index) % order * inverses[index + 1] % order;
    }

    for (int64_t value : result) {
        cout << value << ' ';
    }
}
