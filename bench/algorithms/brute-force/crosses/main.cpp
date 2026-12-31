#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t rows, columns, area;
    cin >> rows >> columns >> area;
    int64_t total = 0;

    for (int64_t a = 0; 2 * a < rows; a++) {
        for (int64_t b = 0; 2 * b < columns; b++) {
            int64_t whole = (2 * a + 1) * (2 * b + 1);

            if (whole == area) {
                int64_t nested = 2 * (a + 1) * (b + 1) - 1;
                total += nested * (rows - 2 * a) * (columns - 2 * b);
            }
            if (whole >= area) {
                break;
            }

            for (int64_t c = 0; c < a; c++) {
                int64_t step = 2 * (2 * c + 1);
                int64_t d = b + (area - whole) / step;

                if ((area - whole) % step == 0 && 2 * d < columns) {
                    total += 2 * (rows - 2 * a) * (columns - 2 * d);
                }
            }
        }
    }

    cout << total << '\n';
}
