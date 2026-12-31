#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t columns, blocked;
    cin >> columns >> blocked;
    Factorials factorials(2 * columns, modulo);
    vector<int64_t> counts = {0};

    for (int64_t paths = 1; paths <= columns; paths++) {
        int64_t unused = columns - 1 - paths;
        int64_t inner = unused * factorials.choose(unused - 1, blocked - 2);
        counts.push_back((inner + 2 * factorials.choose(unused, blocked - 1)) % modulo);
    }

    int64_t all = factorials.choose(2 * columns - 2, blocked);
    counts[0] = ((all - sumOf(counts)) % modulo + modulo) % modulo;

    for (int64_t own : counts) {
        cout << own << ' ';
    }
}
