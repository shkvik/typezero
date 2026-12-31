#include "../../shared/shared.hpp"

using namespace std;

bool canShow(const vector<set<int64_t>>& cubes, const string& digits, int used) {
    if (digits.empty()) {
        return true;
    }

    for (size_t index = 0; index < cubes.size(); index++) {
        bool isFree = (used >> index & 1) == 0;
        if (isFree && cubes[index].contains(digits[0] - '0') &&
            canShow(cubes, digits.substr(1), used | 1 << index)) {
            return true;
        }
    }

    return false;
}

int main() {
    int64_t count;
    cin >> count;
    vector<set<int64_t>> cubes;

    for (int64_t index = 0; index < count; index++) {
        vector<int64_t> sides = readInts(6);
        cubes.emplace_back(sides.begin(), sides.end());
    }

    int64_t value = 1;

    while (canShow(cubes, to_string(value), 0)) {
        value++;
    }

    cout << value - 1 << '\n';
}
