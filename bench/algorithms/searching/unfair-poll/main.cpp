#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t rows, columns, questions, x, y;
    cin >> rows >> columns >> questions >> x >> y;
    vector<int64_t> order;

    for (int64_t row = 0; row < rows; row++) {
        order.push_back(row);
    }

    for (int64_t row = rows - 2; row > 0; row--) {
        order.push_back(row);
    }

    int64_t period = ssize(order) * columns;
    vector<int64_t> counts(rows * columns);
    int64_t left = questions % period;

    for (int64_t row : order) {
        for (int64_t column = 0; column < columns; column++) {
            counts[row * columns + column] += questions / period + (left-- > 0 ? 1 : 0);
        }
    }

    auto [least, most] = ranges::minmax(counts);
    cout << most << ' ' << least << ' ' << counts[(x - 1) * columns + y - 1] << '\n';
}
