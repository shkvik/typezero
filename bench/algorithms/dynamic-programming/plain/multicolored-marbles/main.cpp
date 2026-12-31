#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t marbles;
    cin >> marbles;
    int64_t own = 0;
    int64_t other = 0;

    for (int64_t index = 0; index < marbles; index++) {
        own = exchange(other, (own + other + 1) % modulo);
    }

    cout << (own + other) % modulo << '\n';
}
