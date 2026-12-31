#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t left, step;
    cin >> left >> step;
    int64_t days = 0;

    while (left > 0) {
        days++;
        left--;

        if (days % step == 0) {
            left++;
        }
    }

    cout << days << '\n';
}
