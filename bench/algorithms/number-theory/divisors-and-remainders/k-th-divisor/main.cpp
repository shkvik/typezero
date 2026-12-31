#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t value, place;
    cin >> value >> place;
    vector<int64_t> divisors;

    for (int64_t divisor = 1; divisor * divisor <= value; divisor++) {
        if (value % divisor == 0) {
            divisors.push_back(divisor);
        }
    }

    for (int64_t index = int64_t(divisors.size()) - 1; index >= 0; index--) {
        if (divisors[index] * divisors[index] != value) {
            divisors.push_back(value / divisors[index]);
        }
    }

    cout << (place > int64_t(divisors.size()) ? -1 : divisors[place - 1]) << '\n';
}
