#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t days;
    cin >> days;
    vector<int64_t> sizes = readInts(days);
    int64_t last = sizes.back();

    if (last == 15) {
        cout << "DOWN\n";
    } else if (last == 0) {
        cout << "UP\n";
    } else if (days == 1) {
        cout << "-1\n";
    } else {
        cout << (last > sizes[days - 2] ? "UP" : "DOWN") << '\n';
    }
}
