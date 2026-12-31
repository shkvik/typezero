#include "../../shared/shared.hpp"

using namespace std;

int main() {
    vector<vector<int64_t>> lines = {readInts(3), readInts(3), readInts(3)};
    int64_t sum = 0;

    for (const vector<int64_t>& line : lines) {
        sum += line[0] + line[1] + line[2];
    }

    for (int index = 0; index < 3; index++) {
        vector<int64_t>& line = lines[index];
        line[index] = sum / 2 - line[0] - line[1] - line[2];
        cout << line[0] << ' ' << line[1] << ' ' << line[2] << '\n';
    }
}
