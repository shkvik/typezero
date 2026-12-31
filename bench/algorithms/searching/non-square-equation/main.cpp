#include "../../shared/shared.hpp"

using namespace std;

int64_t digitSum(int64_t value) {
    int64_t sum = 0;

    for (int64_t rest = value; rest > 0; rest /= 10) {
        sum += rest % 10;
    }

    return sum;
}

int main() {
    int64_t size;
    cin >> size;
    int64_t middle = sqrt(static_cast<double>(size));

    for (int64_t x = max<int64_t>(1, middle - 100); x <= middle + 1; x++) {
        if (x * (x + digitSum(x)) == size) {
            cout << x << '\n';

            return 0;
        }
    }

    cout << "-1\n";
}
