#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t left;
    cin >> left;
    vector<int64_t> pages = readInts(7);
    int64_t day = 0;

    while (left > pages[day % 7]) {
        left -= pages[day % 7];
        day++;
    }

    cout << day % 7 + 1 << '\n';
}
