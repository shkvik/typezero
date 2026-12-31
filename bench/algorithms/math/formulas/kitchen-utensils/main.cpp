#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t left, guests;
    cin >> left >> guests;
    unordered_map<int64_t, int64_t> counts;

    for (int64_t kind : readInts(left)) {
        counts[kind]++;
    }

    int64_t dishes = 0;

    for (auto [kind, count] : counts) {
        dishes = max(dishes, (count + guests - 1) / guests);
    }

    cout << ssize(counts) * dishes * guests - left << '\n';
}
