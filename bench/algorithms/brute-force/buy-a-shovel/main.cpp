#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t price, coin;
    cin >> price >> coin;
    int64_t count = 1;

    while (count * price % 10 != 0 && count * price % 10 != coin) {
        count++;
    }

    cout << count << '\n';
}
