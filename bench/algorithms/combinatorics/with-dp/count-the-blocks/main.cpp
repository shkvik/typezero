#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t digits;
    cin >> digits;
    vector<int64_t> powers = {1};

    for (int64_t index = 0; index < digits; index++) {
        powers.push_back(powers.back() * 10 % modulo);
    }

    for (int64_t unused = digits - 1; unused >= 1; unused--) {
        cout << (180 * powers[unused - 1] + (unused - 1) * 810 * at(powers, unused - 2)) % modulo << ' ';
    }

    cout << "10\n";
}
