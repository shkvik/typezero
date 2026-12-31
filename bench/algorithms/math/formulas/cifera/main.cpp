#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t base, number;
    cin >> base >> number;
    int64_t value = base;
    int64_t importance = 0;

    while (value < number) {
        value *= base;
        importance++;
    }
    if (value == number) {
        cout << "YES\n" << importance << '\n';
    } else {
        cout << "NO\n";
    }
}
