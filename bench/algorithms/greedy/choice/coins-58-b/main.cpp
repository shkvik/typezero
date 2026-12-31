#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t coin;
    cin >> coin;
    cout << coin;

    while (coin > 1) {
        int64_t factor = 2;

        while (coin % factor != 0) {
            factor++;
        }

        coin /= factor;
        cout << ' ' << coin;
    }

    cout << '\n';
}
