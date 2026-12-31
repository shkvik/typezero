#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> pieces = readInts(size / 2);
    sort(pieces.begin(), pieces.end());
    int64_t black = 0;
    int64_t white = 0;

    for (int64_t index = 0; index < size / 2; index++) {
        black += abs(pieces[index] - 1 - 2 * index);
        white += abs(pieces[index] - 2 - 2 * index);
    }

    cout << min(black, white) << '\n';
}
