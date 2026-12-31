#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'003;

// The even or the odd coefficients of a product.
vector<int64_t> product(const vector<int64_t>& one, const vector<int64_t>& other, size_t shift) {
    vector<int64_t> result((one.size() + other.size()) / 2);

    for (size_t first = 0; first < one.size(); first++) {
        for (size_t second = (first + shift) % 2; second < other.size(); second += 2) {
            int64_t& place = result[(first + second) / 2];
            place = (place + one[first] * other[second]) % modulo;
        }
    }

    return result;
}

int main() {
    int64_t width, widest, highest;
    cin >> width >> widest >> highest;
    // The walls of each width are a fraction of two polynomials.
    vector<int64_t> upper = {1};
    vector<int64_t> lower = {1};
    int64_t ways = 1;

    for (int64_t index = 0; index <= widest; index++) {
        lower.push_back(modulo - ways);
        ways = ways * highest % modulo;
    }

    for (int64_t rest = width + 1; rest > 0; rest /= 2) {
        vector<int64_t> mirror = lower;

        for (size_t index = 1; index < mirror.size(); index += 2) {
            mirror[index] = modulo - mirror[index];
        }

        upper = product(upper, mirror, rest % 2);
        lower = product(lower, mirror, 0);
    }

    cout << upper[0] * power(lower[0], modulo - 2, modulo) % modulo << '\n';
}
