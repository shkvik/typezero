#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t number;
    cin >> number;
    int64_t best = 1;

    for (int64_t size = 1; size <= 10; size++) {
        int64_t divisor = ((1 << size) - 1) << (size - 1);

        if (number % divisor == 0) {
            best = divisor;
        }
    }

    cout << best << '\n';
}
