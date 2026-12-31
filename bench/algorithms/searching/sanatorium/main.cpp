#include "../../shared/shared.hpp"

using namespace std;

int main() {
    vector<int64_t> meals = readInts(3);
    int64_t most = ranges::max(meals);
    int64_t missed = 0;

    for (int64_t count : meals) {
        missed += max<int64_t>(0, most - 1 - count);
    }

    cout << missed << '\n';
}
