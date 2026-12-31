#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t tabs, cursor, first, last;
    cin >> tabs >> cursor >> first >> last;
    int64_t toFirst = abs(cursor - first);
    int64_t toLast = abs(cursor - last);

    if (first == 1 && last == tabs) {
        cout << 0 << '\n';
    } else if (first == 1) {
        cout << toLast + 1 << '\n';
    } else if (last == tabs) {
        cout << toFirst + 1 << '\n';
    } else {
        cout << min(toFirst, toLast) + last - first + 2 << '\n';
    }
}
