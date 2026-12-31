#include "../../shared/shared.hpp"

using namespace std;

int64_t destroyed(const vector<int64_t>& balls, int64_t place, int64_t color) {
    vector<int64_t> row = balls;
    row.insert(row.begin() + place, color);

    for (size_t from = 0; from < row.size();) {
        size_t to = from;

        while (to < row.size() && row[to] == row[from]) {
            to++;
        }
        if (to - from >= 3) {
            row.erase(row.begin() + from, row.begin() + to);
            from = 0;
        } else {
            from = to;
        }
    }

    return max<int64_t>(0, ssize(balls) - ssize(row));
}

int main() {
    int64_t size, colors, color;
    cin >> size >> colors >> color;
    vector<int64_t> balls = readInts(size);
    int64_t most = 0;

    for (int64_t place = 0; place <= size; place++) {
        most = max(most, destroyed(balls, place, color));
    }

    cout << most << '\n';
}
