#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t left;
    cin >> left;
    int64_t sum = left;
    int64_t factor = 2;

    while (left > 1) {
        if (factor * factor > left) {
            sum++;
            break;
        }
        if (left % factor == 0) {
            left /= factor;
            sum += left;
        } else {
            factor++;
        }
    }

    cout << sum << '\n';
}
