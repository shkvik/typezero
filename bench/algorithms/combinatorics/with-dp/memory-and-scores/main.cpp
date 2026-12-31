#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t first, second, most, turns;
    cin >> first >> second >> most >> turns;
    int64_t width = 2 * most + 1;
    int64_t size = 4 * most * turns + 1;
    vector<int64_t> ways(size);
    ways[0] = 1;

    for (int64_t turn = 1; turn <= 2 * turns; turn++) {
        vector<int64_t> later(size);
        int64_t sum = 0;

        for (int64_t place = 0; place <= turn * 2 * most; place++) {
            sum = (sum + ways[place] + (place >= width ? modulo - ways[place - width] : 0)) % modulo;
            later[place] = sum;
        }

        ways = later;
    }

    int64_t total = 0;

    for (int64_t place = max<int64_t>(0, 2 * most * turns + second - first + 1); place < size; place++) {
        total += ways[place];
    }

    cout << total % modulo << '\n';
}
