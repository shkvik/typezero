#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> values = readInts(size);
    values.push_back(1001);
    int64_t longest = 0;
    int64_t run = 1;
    int64_t last = 0;

    for (int64_t value : values) {
        run = value == last + 1 ? run + 1 : 1;
        longest = max(longest, run - 2);
        last = value;
    }

    cout << longest << '\n';
}
