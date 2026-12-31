#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t wanted, first, second;
    cin >> wanted >> first >> second;
    int64_t share = power(first + second, modulo - 2, modulo);
    int64_t chanceA = first * share % modulo;
    int64_t chanceB = second * share % modulo;
    int64_t odds = first * power(second, modulo - 2, modulo) % modulo;
    vector<vector<int64_t>> expect(wanted + 1, vector<int64_t>(wanted + 1));

    for (int64_t letters = wanted; letters >= 1; letters--) {
        for (int64_t pairs = wanted; pairs >= 0; pairs--) {
            if (letters + pairs >= wanted) {
                expect[letters][pairs] = (letters + pairs + odds) % modulo;
            } else {
                int64_t own =
                    chanceA * expect[letters + 1][pairs] + chanceB * expect[letters][pairs + letters];
                expect[letters][pairs] = own % modulo;
            }
        }
    }

    cout << expect[1][0] << '\n';
}
