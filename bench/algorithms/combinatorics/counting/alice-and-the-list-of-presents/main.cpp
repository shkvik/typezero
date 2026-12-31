#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t kinds, boxes;
    cin >> kinds >> boxes;
    cout << power(power(2, boxes, modulo) - 1 + modulo, kinds, modulo) << '\n';
}
