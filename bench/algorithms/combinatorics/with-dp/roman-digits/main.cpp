#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t digits;
    cin >> digits;
    // From eleven digits on each new one adds 49 numbers.
    int64_t near = min<int64_t>(digits, 11);
    set<int64_t> sums;

    for (int64_t one = 0; one <= near; one++) {
        for (int64_t five = 0; one + five <= near; five++) {
            for (int64_t ten = 0; one + five + ten <= near; ten++) {
                sums.insert(one + 5 * five + 10 * ten + 50 * (near - one - five - ten));
            }
        }
    }

    cout << int64_t(sums.size()) + 49 * (digits - near) << '\n';
}
