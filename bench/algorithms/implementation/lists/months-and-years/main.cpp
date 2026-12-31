#include "../../../shared/shared.hpp"

using namespace std;

constexpr array<int64_t, 12> year = {31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31};

bool isSame(const vector<int64_t>& wanted, int64_t start, int64_t leap) {
    for (int64_t index = 0; index < ssize(wanted); index++) {
        int64_t month = start + index;
        int64_t extra = month / 12 == leap && month % 12 == 1 ? 1 : 0;

        if (year[month % 12] + extra != wanted[index]) {
            return false;
        }
    }

    return true;
}

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> wanted = readInts(size);
    bool isPossible = false;

    for (int64_t start = 0; start < 12; start++) {
        for (int64_t leap = 0; leap < 5; leap++) {
            isPossible |= isSame(wanted, start, leap);
        }
    }

    cout << (isPossible ? "Yes" : "No") << '\n';
}
