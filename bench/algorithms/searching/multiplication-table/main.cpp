#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t rows, columns, place;
    cin >> rows >> columns >> place;
    auto notAbove = [&](int64_t value) {
        int64_t count = 0;

        for (int64_t row = 1; row <= rows; row++) {
            count += min(columns, value / row);
        }

        return count;
    };

    int64_t low = 1;
    int64_t high = rows * columns;

    while (low < high) {
        int64_t middle = (low + high) / 2;

        if (notAbove(middle) >= place) {
            high = middle;
        } else {
            low = middle + 1;
        }
    }

    cout << low << '\n';
}
