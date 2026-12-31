#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    vector<int64_t> have = readInts(5);
    cout << min({have[0], have[1], have[2] / 2, have[3] / 7, have[4] / 4}) << '\n';
}
