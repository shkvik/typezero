#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t a, b;
    cin >> a >> b;

    if (a == b) {
        cout << "infinity\n";

        return 0;
    }

    int64_t gap = a - b;
    set<int64_t> divisors;

    for (int64_t divisor = 1; divisor * divisor <= gap; divisor++) {
        if (gap % divisor == 0) {
            divisors.insert(divisor);
            divisors.insert(gap / divisor);
        }
    }

    cout << ranges::count_if(divisors, [&](int64_t divisor) { return divisor > b; }) << '\n';
}
