#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    vector<int64_t> sides = readInts(3);
    int64_t strokes;
    cin >> strokes;
    sort(sides.begin(), sides.end());
    int64_t first = min(sides[0] - 1, strokes / 3);
    int64_t second = min(sides[1] - 1, (strokes - first) / 2);
    int64_t third = min(sides[2] - 1, strokes - first - second);
    cout << (first + 1) * (second + 1) * (third + 1) << '\n';
}
