#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t rows, columns;
    cin >> rows >> columns;
    vector<string> cake = readList<string>(rows);
    int64_t cells = 0;

    for (const string& line : cake) {
        for (int64_t column = 0; column < columns; column++) {
            bool isFree = ranges::all_of(cake, [&](const string& other) { return other[column] != 'S'; });

            if (isFree || !line.contains('S')) {
                cells++;
            }
        }
    }

    cout << cells << '\n';
}
