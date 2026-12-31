#include "../../../shared/shared.hpp"

using namespace std;

int64_t digitSum(int64_t value) {
    return value == 0 ? 0 : value % 10 + digitSum(value / 10);
}

int main() {
    int64_t value;
    cin >> value;

    while (digitSum(value) % 4 != 0) {
        value++;
    }

    cout << value << '\n';
}
