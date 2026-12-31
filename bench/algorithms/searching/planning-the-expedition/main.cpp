#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t people, size;
    cin >> people >> size;
    array<int64_t, 101> counts = {};

    for (int64_t kind : readInts(size)) {
        counts[kind]++;
    }

    int64_t days = 0;

    for (int64_t length = 1; length <= 100; length++) {
        int64_t fed = 0;

        for (int64_t count : counts) {
            fed += count / length;
        }
        if (fed >= people) {
            days = length;
        }
    }

    cout << days << '\n';
}
