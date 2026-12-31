#include "../../../shared/shared.hpp"

using namespace std;

int64_t painted(int64_t rows, int64_t columns, int64_t layer) {
    int64_t height = rows - 2 * layer;
    int64_t width = columns - 2 * layer;

    return height > 0 && width > 0 ? (height * width + 1) / 2 : 0;
}

int main() {
    int64_t rows, columns, times;
    cin >> rows >> columns >> times;
    cout << painted(rows, columns, times - 1) - painted(rows, columns, times) << '\n';
}
