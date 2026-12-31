#include "../../../shared/shared.hpp"

using namespace std;

vector<string> turned(const vector<string>& rows) {
    vector<string> result(rows.size());

    for (size_t column = 0; column < rows.size(); column++) {
        for (size_t row = rows.size(); row > 0; row--) {
            result[column] += rows[row - 1][column];
        }
    }

    return result;
}

int main() {
    int64_t size;
    cin >> size;
    vector<string> first = readList<string>(size);
    vector<string> second = readList<string>(size);
    vector<string> flipped(second.rbegin(), second.rend());
    bool isSame = false;

    for (int turn = 0; turn < 4; turn++) {
        isSame |= first == second || first == flipped;
        first = turned(first);
    }

    cout << (isSame ? "Yes" : "No") << '\n';
}
