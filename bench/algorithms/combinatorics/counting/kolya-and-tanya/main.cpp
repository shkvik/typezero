#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t size;
    cin >> size;
    cout << (power(27, size, modulo) - power(7, size, modulo) + modulo) % modulo << '\n';
}
