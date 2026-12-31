#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;
constexpr array<int64_t, 3> primes = {998'244'353, 167'772'161, 469'762'049};

// The number theoretic transform; 3 is a primitive root of all the primes.
void transformValues(vector<int64_t>& values, int64_t root, int64_t prime) {
    size_t size = values.size();

    for (size_t index = 1, reversed = 0; index < size; index++) {
        size_t bit = size >> 1;

        for (; (reversed & bit) != 0; bit >>= 1) {
            reversed ^= bit;
        }

        reversed ^= bit;

        if (index < reversed) {
            swap(values[index], values[reversed]);
        }
    }

    for (size_t half = 1; half < size; half *= 2) {
        int64_t step = power(root, (prime - 1) / int64_t(half * 2), prime);

        for (size_t start = 0; start < size; start += half * 2) {
            int64_t factor = 1;

            for (size_t index = start; index < start + half; index++) {
                int64_t even = values[index];
                int64_t odd = values[index + half] * factor % prime;
                values[index] = (even + odd) % prime;
                values[index + half] = (even - odd + prime) % prime;
                factor = factor * step % prime;
            }
        }
    }
}

vector<int64_t> spectrum(const vector<int64_t>& list, size_t size, int64_t prime) {
    vector<int64_t> values(size);

    for (size_t index = 0; index < list.size(); index++) {
        values[index] = list[index] % prime;
    }

    transformValues(values, 3, prime);

    return values;
}

vector<int64_t> multiplied(const vector<int64_t>& first, const vector<int64_t>& second, size_t size,
                           int64_t prime) {
    vector<int64_t> result = spectrum(first, size, prime);
    vector<int64_t> other = spectrum(second, size, prime);

    for (size_t index = 0; index < size; index++) {
        result[index] = result[index] * other[index] % prime;
    }

    transformValues(result, power(3, prime - 2, prime), prime);
    int64_t inverse = power(size, prime - 2, prime);

    for (int64_t& value : result) {
        value = value * inverse % prime;
    }

    return result;
}

// The exact products are found from their rests modulo three primes.
vector<int64_t> convolved(const vector<int64_t>& first, const vector<int64_t>& second) {
    size_t size = bit_ceil(first.size() + second.size());
    auto [one, two, three] = primes;
    array<vector<int64_t>, 3> parts;

    for (size_t index = 0; index < 3; index++) {
        parts[index] = multiplied(first, second, size, primes[index]);
    }

    int64_t inverseTwo = power(one, two - 2, two);
    int64_t inverseThree = power(one * two % three, three - 2, three);
    vector<int64_t> result(first.size());

    for (size_t index = 0; index < result.size(); index++) {
        int64_t a = parts[0][index];
        int64_t b = ((parts[1][index] - a) % two + two) * inverseTwo % two;
        int64_t low = a + b * one;
        int64_t c = ((parts[2][index] - low) % three + three) * inverseThree % three;
        result[index] = (low + c * (one * two % modulo)) % modulo;
    }

    return result;
}

// The sequences of both lengths, one after the other.
vector<int64_t> joined(vector<int64_t> first, const vector<int64_t>& second, int64_t steps) {
    int64_t shift = power(2, steps, modulo);
    int64_t factor = 1;

    for (int64_t& value : first) {
        value = value * factor % modulo;
        factor = factor * shift % modulo;
    }

    return convolved(first, second);
}

int main() {
    int64_t length, bits;
    cin >> length >> bits;

    if (length > bits) {
        cout << "0\n";

        return 0;
    }

    Factorials factorials(bits, modulo);
    vector<int64_t> single(bits + 1);

    for (int64_t index = 1; index <= bits; index++) {
        single[index] = power(factorials.of(index), modulo - 2, modulo);
    }

    vector<int64_t> current = single;
    int64_t steps = 1;

    for (int bit = int(bit_width(uint64_t(length))) - 2; bit >= 0; bit--) {
        current = joined(current, vector<int64_t>(current), steps);
        steps *= 2;

        if ((length >> bit & 1) == 1) {
            current = joined(current, single, 1);
            steps++;
        }
    }

    int64_t total = 0;

    for (int64_t index = 0; index <= bits; index++) {
        total = (total + current[index] * factorials.arrange(bits, index)) % modulo;
    }

    cout << total << '\n';
}
