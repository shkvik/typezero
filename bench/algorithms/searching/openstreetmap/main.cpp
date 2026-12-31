#include "../../shared/shared.hpp"

using namespace std;

// The smallest value among the last "width" ones.
class Window {
    int64_t width;
    deque<pair<int64_t, int64_t>> values;

public:
    explicit Window(int64_t width) : width(width) {}

    int64_t push(int64_t place, int64_t value) {
        while (!values.empty() && values.back().second >= value) {
            values.pop_back();
        }

        values.emplace_back(place, value);

        if (values.front().first + width <= place) {
            values.pop_front();
        }

        return values.front().second;
    }
};

int main() {
    int64_t rows, columns, height, width, value, x, y, z;
    cin >> rows >> columns >> height >> width >> value >> x >> y >> z;
    int64_t wide = columns - width + 1;
    vector<int64_t> least(rows * wide);

    for (int64_t row = 0; row < rows; row++) {
        Window line(width);

        for (int64_t column = 0; column < columns; column++) {
            int64_t own = line.push(column, value);

            if (column >= width - 1) {
                least[row * wide + column - width + 1] = own;
            }

            value = (value * x + y) % z;
        }
    }

    int64_t total = 0;

    for (int64_t column = 0; column < wide; column++) {
        Window line(height);

        for (int64_t row = 0; row < rows; row++) {
            int64_t own = line.push(row, least[row * wide + column]);

            if (row >= height - 1) {
                total += own;
            }
        }
    }

    cout << total << '\n';
}
