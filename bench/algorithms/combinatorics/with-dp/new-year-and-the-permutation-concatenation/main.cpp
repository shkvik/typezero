#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t size;
    cin >> size;
    int64_t share = 1;
    int64_t lost = 0;

    for (int64_t factor = size; factor > 1; factor--) {
        share = share * factor % modulo;
        lost = (lost + share) % modulo;
    }

    cout << (share * size - lost + modulo) % modulo << '\n';
}
