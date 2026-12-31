#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

bool isGood(int64_t value, int64_t a, int64_t b) {
    for (; value > 0; value /= 10) {
        if (value % 10 != a && value % 10 != b) {
            return false;
        }
    }

    return true;
}

int main() {
    int64_t a, b, length;
    cin >> a >> b >> length;
    Factorials factorials(length, modulo);
    int64_t total = 0;

    for (int64_t taken = 0; taken <= length; taken++) {
        if (isGood(taken * a + (length - taken) * b, a, b)) {
            total = (total + factorials.choose(length, taken)) % modulo;
        }
    }

    cout << total << '\n';
}
