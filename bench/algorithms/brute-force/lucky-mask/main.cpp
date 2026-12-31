#include "../../shared/shared.hpp"

using namespace std;

int64_t maskOf(int64_t value) {
    int64_t mask = 0;
    int64_t unit = 1;

    for (int64_t rest = value; rest > 0; rest /= 10) {
        if (rest % 10 == 4 || rest % 10 == 7) {
            mask += rest % 10 * unit;
            unit *= 10;
        }
    }

    return mask;
}

int main() {
    int64_t start, mask;
    cin >> start >> mask;
    int64_t number = start + 1;

    while (maskOf(number) != mask) {
        number++;
    }

    cout << number << '\n';
}
