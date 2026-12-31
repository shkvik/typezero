#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> figures = readInts(size);
    int64_t points = 0;

    for (int64_t index = 1; index < size; index++) {
        int64_t pair = figures[index - 1] * figures[index];

        if (pair == 6) {
            cout << "Infinite\n";

            return 0;
        }

        points += pair == 2 ? 3 : 4;

        if (index > 1 && figures[index - 2] == 3 && figures[index - 1] == 1 && figures[index] == 2) {
            points--;
        }
    }

    cout << "Finite\n" << points << '\n';
}
