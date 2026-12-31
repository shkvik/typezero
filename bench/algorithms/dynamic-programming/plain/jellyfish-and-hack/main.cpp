#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

// The permutations by the number of steps are a polynomial; it is found from its values in many points.
struct Counting {
    int64_t size;
    int64_t degree;
    vector<int64_t> inverses = {0, 1};

    explicit Counting(int64_t size) : size(size), degree(size * (size + 1) / 2) {
        for (int64_t index = 2; index <= degree + 1; index++) {
            inverses.push_back((modulo - modulo / index) * inverses[modulo % index] % modulo);
        }
    }

    int64_t atLeast(int64_t limit) const {
        if (limit > degree) {
            return 0;
        }

        vector<int64_t> all = productOfPoints();
        int64_t scale = degree % 2 == 0 ? 1 : modulo - 1;

        for (int64_t index = 1; index <= degree; index++) {
            scale = scale * inverses[index] % modulo;
        }

        int64_t total = 0;

        for (int64_t point = 0; point <= degree; point++) {
            int64_t coefficient = 0;
            int64_t sum = 0;

            for (int64_t place = degree + 1; place > limit; place--) {
                coefficient = (all[place] + point * coefficient) % modulo;
                sum += coefficient;
            }

            total = (total + sum % modulo * scale % modulo * valueAt(point)) % modulo;
            scale = scale * (degree - point) % modulo * inverses[point + 1] % modulo;
            scale = (modulo - scale) % modulo;
        }

        return total;
    }

    // The product of x - point for all the points.
    vector<int64_t> productOfPoints() const {
        vector<int64_t> result = {1};

        for (int64_t point = 0; point <= degree; point++) {
            int64_t before = 0;

            for (int64_t& value : result) {
                before = exchange(value, (before + (modulo - point) * value) % modulo);
            }

            result.push_back(before);
        }

        return result;
    }

    int64_t valueAt(int64_t point) const {
        vector<int64_t> values = {1};
        int64_t powered = 1;
        int64_t factorial = 1;

        for (int64_t length = 1; length <= size; length++) {
            int64_t sum = 0;

            for (int64_t first = 0; first < length; first++) {
                sum += values[first] * values[length - 1 - first];

                if (sum >= 8'000'000'000'000'000'000) {
                    sum %= modulo;
                }
            }

            powered = powered * point % modulo;
            factorial = factorial * length % modulo;
            values.push_back(sum % modulo * powered % modulo * inverses[length] % modulo);
        }

        return values.back() * factorial % modulo;
    }
};

int main() {
    int64_t size, limit;
    cin >> size >> limit;
    cout << Counting(size).atLeast(limit) << '\n';
}
