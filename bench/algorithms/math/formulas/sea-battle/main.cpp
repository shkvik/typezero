#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    vector<int64_t> sides = readInts(4);
    cout << 2 * (sides[0] + sides[1] + sides[3]) + 4 << '\n';
}
