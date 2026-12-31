#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t second, divisor, most;
    cin >> second >> divisor >> most;
    int64_t first = divisor - second % divisor;

    if (first + second > most) {
        cout << "-1\n";

        return 0;
    }

    for (; first + second <= most; first += divisor) {
        cout << first << ' ';
    }
}
