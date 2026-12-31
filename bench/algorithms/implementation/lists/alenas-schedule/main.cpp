#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> pairs = readInts(size);
    int64_t count = 0;

    for (int64_t index = 0; index < size; index++) {
        bool isNear = at(pairs, index - 1) == 1 && at(pairs, index + 1) == 1;

        if (pairs[index] == 1 || isNear) {
            count++;
        }
    }

    cout << count << '\n';
}
