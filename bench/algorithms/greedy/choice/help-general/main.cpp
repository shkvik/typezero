#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t rows, columns;
    cin >> rows >> columns;
    int64_t least = min(rows, columns);
    int64_t most = max(rows, columns);

    if (least == 1) {
        cout << most << '\n';
    } else if (least == 2) {
        cout << most / 4 * 4 + min<int64_t>(most % 4, 2) * 2 << '\n';
    } else {
        cout << (rows * columns + 1) / 2 << '\n';
    }
}
