#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t moves;
    cin >> moves;
    int64_t states = Factorials(2 * moves + 2, modulo).choose(2 * moves + 2, moves + 1);
    cout << (states + modulo - 1) % modulo << '\n';
}
