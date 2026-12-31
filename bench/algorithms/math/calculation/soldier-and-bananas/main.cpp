#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t price, money, bananas;
    cin >> price >> money >> bananas;
    cout << max<int64_t>(0, price * bananas * (bananas + 1) / 2 - money) << '\n';
}
