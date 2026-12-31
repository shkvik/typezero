#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t size, columns, points;
    cin >> size >> columns >> points;
    Factorials factorials(size, modulo);
    vector<int64_t> ways(points + 1);
    ways[0] = 1;

    for (int64_t column = 0; column < size; column++) {
        int64_t repeats = (columns - column + size - 1) / size;
        vector<int64_t> fills;

        for (int64_t filled = 0; filled <= size; filled++) {
            fills.push_back(power(factorials.choose(size, filled), repeats, modulo));
        }

        vector<int64_t> later(points + 1);

        for (int64_t sum = 0; sum <= min(points, (column + 1) * size); sum++) {
            for (int64_t filled = 0; filled <= min(size, sum); filled++) {
                later[sum] = (later[sum] + ways[sum - filled] * fills[filled]) % modulo;
            }
        }

        ways = later;
    }

    cout << ways[points] << '\n';
}
