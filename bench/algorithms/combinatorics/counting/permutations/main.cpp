#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, digits;
    cin >> size >> digits;
    vector<string> numbers = readList<string>(size);
    vector<int> order(digits);
    iota(order.begin(), order.end(), 0);
    int64_t best = INT64_MAX;

    do {
        int64_t least = INT64_MAX;
        int64_t most = 0;

        for (const string& number : numbers) {
            int64_t value = 0;

            for (int place : order) {
                value = value * 10 + number[place] - '0';
            }

            least = min(least, value);
            most = max(most, value);
        }

        best = min(best, most - least);
    } while (ranges::next_permutation(order).found);
    cout << best << '\n';
}
