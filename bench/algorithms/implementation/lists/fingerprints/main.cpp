#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t n, m;
    cin >> n >> m;
    vector<int64_t> digits = readInts(n);
    vector<int64_t> keys = readInts(m);

    for (int64_t digit : digits) {
        if (ranges::count(keys, digit) > 0) {
            cout << digit << ' ';
        }
    }
}
