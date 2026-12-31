#include "../../../shared/shared.hpp"

using namespace std;

// Adds up two sets of digits modulo the base.
vector<int64_t> product(const vector<int64_t>& one, const vector<int64_t>& other, int64_t modulo) {
    size_t base = one.size();
    vector<int64_t> result(base);

    for (size_t i = 0; i < base; i++) {
        for (size_t j = 0; j < base; j++) {
            size_t place = i + j >= base ? i + j - base : i + j;
            result[place] = (result[place] + one[i] * other[j]) % modulo;
        }
    }

    return result;
}

// The numbers by the sum of their digits, if only some digits are allowed.
vector<int64_t> sums(vector<int64_t> square, int64_t digits, int64_t modulo) {
    vector<int64_t> result(square.size());
    result[0] = 1;

    for (int64_t rest = digits; rest > 0; rest /= 2) {
        if (rest % 2 == 1) {
            result = product(result, square, modulo);
        }

        square = product(square, square, modulo);
    }

    return result;
}

int main() {
    int64_t digits, base, modulo;
    cin >> digits >> base >> modulo;
    vector<int64_t> allowed(base);
    vector<int64_t> halves(base, -1);

    for (int64_t digit = 0; digit < base; digit++) {
        halves[2 * digit % base] = digit;
        allowed[digit] = 2 * digit % base == 0 ? 0 : 1;
    }

    vector<int64_t> all = sums(vector<int64_t>(base, 1), digits, modulo);
    vector<int64_t> others = sums(allowed, digits, modulo);
    int64_t total = power(base, digits, modulo);

    for (int64_t sum = 0; sum < base; sum++) {
        int64_t moved = (sum + digits % base * (base - halves[sum])) % base;
        total += modulo - (halves[sum] < 0 ? all[sum] : others[moved]);
    }

    cout << total % modulo << '\n';
}
