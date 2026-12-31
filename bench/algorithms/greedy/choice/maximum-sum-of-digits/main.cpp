#include "../../../shared/shared.hpp"

using namespace std;

int64_t digitSum(int64_t value) {
    int64_t sum = 0;

    for (int64_t rest = value; rest > 0; rest /= 10) {
        sum += rest % 10;
    }

    return sum;
}

int main() {
    int64_t number;
    cin >> number;
    int64_t nines = 0;

    while (nines * 10 + 9 <= number) {
        nines = nines * 10 + 9;
    }

    cout << digitSum(nines) + digitSum(number - nines) << '\n';
}
