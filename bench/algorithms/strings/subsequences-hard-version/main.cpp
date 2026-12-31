#include "../../shared/shared.hpp"

using namespace std;

vector<int64_t> together(const map<char, vector<int64_t>>& last, int64_t length, int64_t wanted) {
    vector<int64_t> result(length + 1);

    for (const auto& [letter, counts] : last) {
        for (int64_t size = 0; size <= length; size++) {
            result[size] = min(wanted, result[size] + counts[size]);
        }
    }

    return result;
}

int main() {
    int64_t length, wanted;
    string text;
    cin >> length >> wanted >> text;
    map<char, vector<int64_t>> last;

    for (char letter : text) {
        vector<int64_t> before = together(last, length, wanted);
        before.insert(before.begin(), 0);
        before.pop_back();
        before[1] = 1;
        last[letter] = before;
    }

    vector<int64_t> counts = together(last, length, wanted);
    counts[0] = 1;
    int64_t left = wanted;
    int64_t price = 0;

    for (int64_t size = length; size >= 0; size--) {
        int64_t taken = min(left, counts[size]);
        price += taken * (length - size);
        left -= taken;
    }

    cout << (left > 0 ? -1 : price) << '\n';
}
