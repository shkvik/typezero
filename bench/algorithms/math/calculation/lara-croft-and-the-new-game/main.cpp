#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t rows, columns, moves;
    cin >> rows >> columns >> moves;

    if (moves < rows) {
        cout << moves + 1 << " 1\n";

        return 0;
    }

    int64_t line = (moves - rows) / (columns - 1);
    int64_t place = (moves - rows) % (columns - 1);
    cout << rows - line << ' ' << (line % 2 == 0 ? place + 2 : columns - place) << '\n';
}
