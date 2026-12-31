#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t rows, columns;
    cin >> rows >> columns;
    vector<bool> seen(20 * columns + 1);
    vector<int64_t> different = {0};
    int64_t found = 0;

    for (int64_t factor = 1; factor < 20; factor++) {
        for (int64_t column = 1; column <= columns; column++) {
            if (!seen[factor * column]) {
                seen[factor * column] = true;
                found++;
            }
        }

        different.push_back(found);
    }

    vector<bool> taken(rows + 1);
    int64_t answer = 1;

    for (int64_t base = 2; base <= rows; base++) {
        if (taken[base]) {
            continue;
        }

        int64_t powers = 0;

        for (int64_t value = base; value <= rows; value *= base) {
            taken[value] = true;
            powers++;
        }

        answer += different[powers];
    }

    cout << answer << '\n';
}
