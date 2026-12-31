#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t first, second, size;
    cin >> first >> second >> size;
    vector<int64_t> parts = readInts(size);

    if (size > 1 && parts.back() == 1) {
        parts.pop_back();
        parts.back()++;
    }

    vector<int64_t> own;

    while (second > 0) {
        own.push_back(first / second);
        first = exchange(second, first % second);
    }

    cout << (own == parts ? "YES" : "NO") << '\n';
}
