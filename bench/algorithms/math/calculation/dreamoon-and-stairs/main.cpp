#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t steps, multiple;
    cin >> steps >> multiple;
    int64_t moves = ((steps + 1) / 2 + multiple - 1) / multiple * multiple;
    cout << (moves <= steps ? moves : -1) << '\n';
}
