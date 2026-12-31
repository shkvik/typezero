#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    vector<int64_t> have = readInts(3);
    vector<int64_t> needed = readInts(3);
    int64_t extra = 0;
    int64_t missing = 0;

    for (int index = 0; index < 3; index++) {
        int64_t gap = have[index] - needed[index];
        extra += max<int64_t>(0, gap) / 2;
        missing += max<int64_t>(0, -gap);
    }

    cout << (extra >= missing ? "Yes" : "No") << '\n';
}
