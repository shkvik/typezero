#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t price;
    cin >> price;
    int64_t coin = 3;

    while (price % coin == 0) {
        coin *= 3;
    }

    cout << price / coin + 1 << '\n';
}
