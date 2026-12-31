#include "../../../shared/shared.hpp"

using namespace std;

int64_t rootUp(int64_t value) {
    int64_t root = sqrt(static_cast<double>(value));

    while (root * root < value) {
        root++;
    }

    while (root > 0 && (root - 1) * (root - 1) >= value) {
        root--;
    }

    return root;
}

int main() {
    int64_t n, m;
    cin >> n >> m;
    vector<int64_t> changes(2 * n + 2);
    int64_t irrational = 0;

    for (int64_t b = 1; b <= n; b++) {
        int64_t lowest = max<int64_t>(0, b * b - m);
        int64_t from = rootUp(lowest);
        int64_t squares = b - from;
        irrational += b * b - lowest - squares;

        if (squares > 0) {
            changes[1]++;
            changes[b - from + 1]--;
            changes[b + from]++;
            changes[2 * b]--;
        }
    }

    int64_t covered = 0;
    int64_t whole = 0;

    for (int64_t change : changes) {
        covered += change;
        whole += covered > 0 ? 1 : 0;
    }

    cout << 2 * irrational + whole << '\n';
}
