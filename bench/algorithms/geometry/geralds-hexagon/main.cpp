#include "../../shared/shared.hpp"

using namespace std;

int main() {
    vector<int64_t> sides = readInts(6);
    int64_t whole = sides[0] + sides[1] + sides[2];
    cout << whole * whole - sides[0] * sides[0] - sides[2] * sides[2] - sides[4] * sides[4] << '\n';
}
