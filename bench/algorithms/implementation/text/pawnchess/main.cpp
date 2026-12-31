#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    vector<string> rows = readList<string>(8);
    int64_t white = 8;
    int64_t black = 8;

    for (int column = 0; column < 8; column++) {
        string line;

        for (const string& row : rows) {
            line += row[column];
        }

        size_t first = line.find_first_not_of('.');

        if (first == string::npos) {
            continue;
        }

        size_t last = line.find_last_not_of('.');

        if (line[first] == 'W') {
            white = min<int64_t>(white, first);
        }
        if (line[last] == 'B') {
            black = min<int64_t>(black, 7 - last);
        }
    }

    cout << (white <= black ? 'A' : 'B') << '\n';
}
