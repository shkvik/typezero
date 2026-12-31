#include "../../../shared/series.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;
constexpr int64_t leafSize = 32;

// What a block of places does with the numbers that come from the blocks after it.
struct Block {
    vector<int64_t> factor = {1};
    vector<int64_t> outer = {0};
    vector<int64_t> slope = {0};
    vector<int64_t> sum = {0};
    vector<int64_t> known = {};
};

vector<int64_t> stepped(const vector<int64_t>& list, int64_t place, int64_t share) {
    vector<int64_t> result(list.size() + 1);
    int64_t still = place * share % modulo;

    for (size_t index = 0; index < list.size(); index++) {
        result[index] = (result[index] + modulo - list[index] * still % modulo) % modulo;
        result[index + 1] = (result[index + 1] + modulo - list[index] * share % modulo) % modulo;
    }

    return result;
}

struct Solver {
    int64_t degree;
    int64_t size;
    Series series;
    Factorials factorials;
    vector<int64_t> inverses = {0, 1};

    Solver(int64_t all, int64_t degree)
        : degree(degree), size(bit_ceil(size_t(degree) + 1)), series(2 * size, modulo),
          factorials(max(all, size), modulo) {
        for (int64_t index = 2; index <= size; index++) {
            inverses.push_back((modulo - modulo / index) * inverses[modulo % index] % modulo);
        }
    }

    vector<int64_t> weights() const {
        vector<int64_t> log;

        for (int64_t index = 0; index < size; index++) {
            log.push_back(index % 2 == 0 ? inverses[index + 1] : modulo - inverses[index + 1]);
        }

        vector<int64_t> result = series.power(log, -degree - 1, size);
        int64_t last = 0;

        for (int64_t& value : result) {
            last = (value - last + modulo) % modulo;
            value = last;
        }

        return result;
    }

    Block leaf(int64_t from, int64_t length, const vector<int64_t>& weight) const {
        Block own;

        for (int64_t done = 0; done < length; done++) {
            int64_t place = from + length - 1 - done;
            int64_t share = inverses[place + 1];
            int64_t value = at(weight, degree - place);

            for (vector<int64_t>* list : {&own.factor, &own.outer, &own.slope, &own.sum}) {
                *list = stepped(*list, place, share);
            }

            own.outer[done + 1] += done + 2;
            own.slope[done + 1]++;
            own.sum[0] += value;

            for (size_t index = 0; index < own.known.size(); index++) {
                own.sum[index + 1] = (own.sum[index + 1] + int64_t(index + 2) * own.known[index]) % modulo;
            }

            own.known.insert(own.known.begin(), value);
        }

        return own;
    }

    Block joined(const Block& first, const Block& second, int64_t half) const {
        auto spectrum = [&](const vector<int64_t>& list) {
            return series.spectrum(list, 2 * half);
        };

        vector<int64_t> factorSpectrum = spectrum(first.factor);
        vector<int64_t> turned = second.known;

        for (int64_t index = 0; index < half; index++) {
            turned[index] = turned[index] * index % modulo;
        }

        Block own;
        own.factor = series.joined(factorSpectrum, spectrum(second.factor));
        own.outer = series.joined(factorSpectrum, spectrum(second.outer));
        own.slope = series.joined(factorSpectrum, spectrum(second.slope));
        vector<int64_t> straight = series.joined(factorSpectrum, spectrum(second.sum));
        vector<int64_t> inner = series.joined(spectrum(first.outer), spectrum(second.known));
        vector<int64_t> last = series.joined(spectrum(first.slope), spectrum(turned));
        own.sum = series.sum(series.sum(straight, inner), last);

        for (vector<int64_t>* list : {&own.factor, &own.outer, &own.slope, &own.sum}) {
            series.restore(*list);
        }

        // The highest coefficient of each product came to the place of the lowest one.
        int64_t top = first.factor[half] * second.factor[half] % modulo;
        own.factor[0] = (own.factor[0] - top + modulo) % modulo;
        own.factor.push_back(top);
        own.outer.push_back(exchange(own.outer[0], 0));
        own.slope.push_back(exchange(own.slope[0], 0));

        for (int64_t index = 1; index <= half; index++) {
            int64_t share = first.slope[index];
            own.outer[index + half] = (own.outer[index + half] + first.outer[index] + half * share) % modulo;
            own.slope[index + half] = (own.slope[index + half] + share) % modulo;
        }

        for (int64_t index = 0; index < half; index++) {
            own.sum[index] = (own.sum[index] + first.sum[index]) % modulo;
        }

        own.known = first.known;
        own.known.insert(own.known.end(), second.known.begin(), second.known.end());

        return own;
    }

    Block block(int64_t from, int64_t length, const vector<int64_t>& weight) const {
        if (length <= leafSize) {
            return leaf(from, length, weight);
        }

        int64_t half = length / 2;

        return joined(block(from, half, weight), block(from + half, half, weight), half);
    }

    vector<int64_t> plain() const {
        vector<int64_t> parts = block(0, size, weights()).sum;
        vector<int64_t> one;
        vector<int64_t> other;
        vector<int64_t> shares = {1};

        for (int64_t index = 0; index <= degree; index++) {
            if (index > 0) {
                shares.push_back(shares.back() * inverses[index] % modulo);
            }

            int64_t own = parts[index] * factorials.of(degree - index) % modulo;
            one.push_back(own * factorials.of(degree) % modulo);
            other.push_back(index % 2 == 0 ? shares[index] : modulo - shares[index]);
        }

        vector<int64_t> moved = series.product(one, other, size);

        for (int64_t index = 0; index <= degree; index++) {
            shares[index] = moved[degree - index] * shares[index] % modulo;
        }

        return shares;
    }
};

int main() {
    int64_t numbers, joins;
    cin >> numbers >> joins;
    Solver solver(numbers, numbers - joins - 1);
    int64_t ways = solver.factorials.choose(numbers - 1, joins);

    for (int64_t index = 0; index < joins; index++) {
        cout << "0 ";
    }

    for (int64_t value : solver.plain()) {
        cout << value * ways % modulo << ' ';
    }
}
