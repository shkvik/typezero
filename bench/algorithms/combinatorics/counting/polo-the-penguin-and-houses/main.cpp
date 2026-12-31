#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t houses, near;
    cin >> houses >> near;
    cout << power(near, near - 1, modulo) * power(houses - near, houses - near, modulo) % modulo << '\n';
}
