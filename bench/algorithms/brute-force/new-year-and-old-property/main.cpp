#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t from, to;
    cin >> from >> to;
    int64_t years = 0;

    for (int64_t length = 2; length <= 61; length++) {
        int64_t whole = (1LL << length) - 1;

        for (int64_t bit = 0; bit < length - 1; bit++) {
            int64_t year = whole - (1LL << bit);

            if (year >= from && year <= to) {
                years++;
            }
        }
    }

    cout << years << '\n';
}
