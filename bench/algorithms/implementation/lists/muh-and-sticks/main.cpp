#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    map<int64_t, int64_t> counts;
    int64_t most = 0;

    for (int64_t length : readInts(6)) {
        most = max(most, ++counts[length]);
    }
    if (most < 4) {
        cout << "Alien\n";
    } else {
        cout << (most == 6 || (most == 4 && counts.size() == 2) ? "Elephant" : "Bear") << '\n';
    }
}
