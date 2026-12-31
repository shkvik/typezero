#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, degree, modulo;
    cin >> size >> degree >> modulo;
    vector<vector<int64_t>> choose(size + 1, vector<int64_t>(size + 1));

    for (int64_t row = 0; row <= size; row++) {
        choose[row][0] = 1 % modulo;

        for (int64_t taken = 1; taken <= row; taken++) {
            choose[row][taken] = (choose[row - 1][taken - 1] + choose[row - 1][taken]) % modulo;
        }
    }

    // The trees where labels grow from the root, by the size and the children of the root.
    vector<vector<int64_t>> ways(size + 1, vector<int64_t>(degree + 1));
    vector<int64_t> inner = {0, 1 % modulo};
    ways[1][0] = 1 % modulo;

    for (int64_t whole = 2; whole <= size; whole++) {
        for (int64_t part = 1; part < whole; part++) {
            int64_t share = choose[whole - 2][part - 1] * inner[part] % modulo;

            for (int64_t children = 1; children <= degree; children++) {
                ways[whole][children] =
                    (ways[whole][children] + ways[whole - part][children - 1] * share) % modulo;
            }
        }

        inner.push_back(accumulate(ways[whole].begin(), ways[whole].end() - 1, int64_t(0)) % modulo);
    }

    int64_t trees = 0;

    for (int64_t above = 0; above < size; above++) {
        for (int64_t up = 0; up <= degree; up++) {
            for (int64_t down = 0; up + down <= degree; down++) {
                if (down != 1) {
                    trees = (trees + ways[above + 1][up] * ways[size - above][down]) % modulo;
                }
            }
        }
    }

    cout << 2 * size * (size - 1) % modulo * trees % modulo << '\n';
}
