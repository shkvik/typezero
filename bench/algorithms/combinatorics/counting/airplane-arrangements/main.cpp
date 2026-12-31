#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t seats, people;
    cin >> seats >> people;
    int64_t circle = seats + 1;
    int64_t share = power(circle, modulo - 2, modulo);
    cout << power(2 * circle, people, modulo) * share % modulo * (circle - people) % modulo << '\n';
}
