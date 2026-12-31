#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t bricks, colors, changes;
    cin >> bricks >> colors >> changes;
    int64_t places = Factorials(bricks, modulo).choose(bricks - 1, changes);
    cout << places * colors % modulo * power(colors - 1, changes, modulo) % modulo << '\n';
}
