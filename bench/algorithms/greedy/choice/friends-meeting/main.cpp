#include "../../../shared/shared.hpp"

using namespace std;

int64_t tired(int64_t steps) {
    return steps * (steps + 1) / 2;
}

int main() {
    int64_t first, second;
    cin >> first >> second;
    int64_t distance = abs(first - second);
    cout << tired(distance / 2) + tired(distance - distance / 2) << '\n';
}
