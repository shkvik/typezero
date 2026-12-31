#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> colors(size + 2, 1);

    for (int64_t price = 2; price <= size + 1; price++) {
        if (colors[price] == 1) {
            for (int64_t other = price * price; other <= size + 1; other += price) {
                colors[other] = 2;
            }
        }
    }

    cout << (size <= 2 ? 1 : 2) << '\n';

    for (int64_t price = 2; price <= size + 1; price++) {
        cout << colors[price] << ' ';
    }
}
