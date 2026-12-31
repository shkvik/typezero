#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t x, y, z, x1, y1, z1;
    cin >> x >> y >> z >> x1 >> y1 >> z1;
    vector<int64_t> faces = readInts(6);
    int64_t sum = 0;
    sum += y < 0 ? faces[0] : y > y1 ? faces[1] : 0;
    sum += z < 0 ? faces[2] : z > z1 ? faces[3] : 0;
    sum += x < 0 ? faces[4] : x > x1 ? faces[5] : 0;
    cout << sum << '\n';
}
