#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t height, width, moves;
    cin >> height >> width >> moves;
    Factorials factorials(1000, modulo);
    cout << factorials.choose(height - 1, 2 * moves) * factorials.choose(width - 1, 2 * moves) % modulo
         << '\n';
}
