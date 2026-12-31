#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t rows, columns;
    cin >> rows >> columns;
    string dots(columns - 1, '.');

    for (int64_t row = 0; row < rows; row++) {
        if (row % 2 == 0) {
            cout << string(columns, '#') << '\n';
        } else {
            cout << (row % 4 == 1 ? dots + '#' : '#' + dots) << '\n';
        }
    }
}
