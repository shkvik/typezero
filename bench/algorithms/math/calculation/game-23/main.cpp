#include "../../../shared/shared.hpp"

using namespace std;

int64_t movesTo(int64_t from, int64_t to) {
    if (from == to) {
        return 0;
    }
    if (from > to) {
        return -1;
    }

    for (int64_t factor : {2, 3}) {
        int64_t moves = movesTo(from * factor, to);

        if (moves >= 0) {
            return moves + 1;
        }
    }

    return -1;
}

int main() {
    int64_t from, to;
    cin >> from >> to;
    cout << movesTo(from, to) << '\n';
}
