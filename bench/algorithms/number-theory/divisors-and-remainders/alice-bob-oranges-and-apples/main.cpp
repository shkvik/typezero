#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t first, second;
    cin >> first >> second;

    if (gcd(first, second) != 1) {
        cout << "Impossible\n";

        return 0;
    }

    while (first != second) {
        if (first > second) {
            int64_t cards = (first - 1) / second;
            cout << cards << 'A';
            first -= cards * second;
        } else {
            int64_t cards = (second - 1) / first;
            cout << cards << 'B';
            second -= cards * first;
        }
    }

    cout << '\n';
}
