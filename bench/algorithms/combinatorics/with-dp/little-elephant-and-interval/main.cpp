#include "../../../shared/shared.hpp"

using namespace std;

int64_t upTo(int64_t most) {
    if (most < 10) {
        return most;
    }

    int64_t first = most;

    while (first >= 10) {
        first /= 10;
    }

    return most / 10 + 9 - (first > most % 10 ? 1 : 0);
}

int main() {
    int64_t from, to;
    cin >> from >> to;
    cout << upTo(to) - upTo(from - 1) << '\n';
}
