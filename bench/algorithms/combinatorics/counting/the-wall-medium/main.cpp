#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'003;

int main() {
    int64_t bricks, width;
    cin >> bricks >> width;
    int64_t walls = Factorials(bricks + width, modulo).choose(bricks + width, width);
    cout << (walls + modulo - 1) % modulo << '\n';
}
