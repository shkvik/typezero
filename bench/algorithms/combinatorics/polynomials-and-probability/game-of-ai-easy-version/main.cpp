#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, modulo;
    cin >> size >> modulo;
    Factorials factorials(size, modulo);
    vector<int64_t> inverses = {1};
    vector<int64_t> longPowers = {1};

    for (int64_t index = 1; index <= size; index++) {
        inverses.push_back(inverses.back() * power(index, modulo - 2, modulo) % modulo);
        longPowers.push_back(longPowers.back() * (size - 1) % modulo);
    }

    int64_t total = 0;

    for (int64_t paths = 1; paths < size; paths++) {
        int64_t alone = 1;

        for (int64_t single = 0; single < paths; single++) {
            int64_t longer = paths - single;
            int64_t rest = size - single;

            if (rest >= 2 * longer) {
                int64_t orders = inverses[single] * inverses[longer] % modulo;
                int64_t cuts = factorials.choose(rest - longer - 1, longer - 1);
                int64_t goals = alone * longPowers[longer] % modulo;
                total = (total + orders * cuts % modulo * goals) % modulo;
            }

            alone = alone * (size - paths) % modulo;
        }
    }

    cout << total * factorials.of(size) % modulo << '\n';
}
