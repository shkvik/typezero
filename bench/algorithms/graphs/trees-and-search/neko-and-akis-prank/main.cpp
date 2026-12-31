#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t pairs;
    cin >> pairs;
    // The nodes of one level of the trie by the number of the open brackets.
    vector<int64_t> ways(pairs + 2);
    int64_t answer = 0;
    ways[0] = 1;

    for (int64_t length = 1; length <= 2 * pairs; length++) {
        vector<int64_t> later(pairs + 2);

        for (int64_t balance = 0; balance <= min(pairs, 2 * pairs - length); balance++) {
            int64_t opened = balance > 0 ? ways[balance - 1] : 0;
            later[balance] = (opened + ways[balance + 1]) % modulo;

            if (length % 2 == 1) {
                answer = (answer + later[balance]) % modulo;
            }
        }

        ways = later;
    }

    cout << answer << '\n';
}
