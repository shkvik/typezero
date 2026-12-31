#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t size;
    cin >> size;
    int64_t ways = Factorials(2 * size, modulo).choose(2 * size - 1, size);
    cout << (2 * ways - size + modulo) % modulo << '\n';
}
