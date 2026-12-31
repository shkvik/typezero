#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t rows, columns;
    cin >> rows >> columns;
    Factorials factorials(rows + columns + 5, modulo);
    auto tips = [&](int64_t height, int64_t last) {
        int64_t own = factorials.choose(last + height - 1, height);

        return own * factorials.choose(columns - last + height - 1, height - 1) % modulo;
    };

    auto part = [&](int64_t width, int64_t height) {
        int64_t own = factorials.choose(width + height - 1, height);

        return own * factorials.choose(width + rows - height - 1, rows - height - 1) % modulo;
    };

    int64_t total = 0;

    for (int64_t height = 1; height < rows; height++) {
        int64_t sum = 0;

        for (int64_t start = 2; start <= columns; start++) {
            sum = (sum + tips(height, start - 1)) % modulo;
            total = (total + sum * tips(rows - height, columns - start + 1)) % modulo;
        }
    }

    for (int64_t border = 1; border < columns; border++) {
        int64_t sum = 0;

        for (int64_t height = 2; height < rows; height++) {
            sum = (sum + part(columns - border, rows - height + 1)) % modulo;
            total = (total + part(border, height) * sum) % modulo;
        }
    }

    cout << 2 * total % modulo << '\n';
}
