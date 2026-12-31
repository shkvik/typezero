#include "../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> taken = {1};

    for (int64_t index = 0; index < size; index++) {
        taken.push_back(taken.back() * (size - index) % modulo);
    }

    int64_t all = taken[size];
    int64_t length = all * size % modulo;
    int64_t answer = length * (length + 1) % modulo * ((modulo + 1) / 2) % modulo;
    vector<int64_t> counts;

    for (int64_t common = 0; common < size - 1; common++) {
        int64_t count = (taken[common + 1] - taken[common] + 2 * at(taken, common - 1) + modulo) % modulo;
        counts.push_back(count);
        answer -= common * count % modulo;
    }

    answer -= (size - 1) * all % modulo;

    for (int64_t index = 0; index < size - 1; index++) {
        int64_t own = all - counts[index] - (index == 0 ? 1 : 0) + modulo;
        answer -= (size + index) * (own % modulo) % modulo;
    }

    cout << (answer % modulo + modulo) % modulo << '\n';
}
