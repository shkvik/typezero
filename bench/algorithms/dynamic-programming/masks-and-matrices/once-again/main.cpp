#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, times;
    cin >> size >> times;
    vector<int64_t> numbers = readInts(size);
    int64_t rounds = min(size, times);
    vector<int64_t> lengths(301);
    vector<int64_t> counts(301);

    for (int64_t round = 0; round < rounds; round++) {
        for (int64_t number : numbers) {
            lengths[number] = *max_element(lengths.begin(), lengths.begin() + number + 1) + 1;
        }
    }

    for (int64_t number : numbers) {
        counts[number]++;
    }

    cout << ranges::max(lengths) + (times - rounds) * ranges::max(counts) << '\n';
}
