#include "../../../shared/shared.hpp"

using namespace std;

int64_t points(int64_t cost, int64_t minute) {
    return max(3 * cost / 10, cost - cost / 250 * minute);
}

int main() {
    int64_t a, b, c, d;
    cin >> a >> b >> c >> d;
    int64_t misha = points(a, c);
    int64_t vasya = points(b, d);
    cout << (misha > vasya ? "Misha" : misha < vasya ? "Vasya" : "Tie") << '\n';
}
