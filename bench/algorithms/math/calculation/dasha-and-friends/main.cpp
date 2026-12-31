#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, length;
    cin >> size >> length;
    vector<int64_t> first = readInts(size);
    vector<int64_t> second = readInts(size);
    bool isSame = false;

    for (int64_t shift = 0; shift < length; shift++) {
        vector<int64_t> moved;

        for (int64_t place : second) {
            moved.push_back((place + shift) % length);
        }

        sort(moved.begin(), moved.end());
        isSame |= moved == first;
    }

    cout << (isSame ? "YES" : "NO") << '\n';
}
