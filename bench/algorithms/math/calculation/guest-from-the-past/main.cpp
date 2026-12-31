#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t left, plastic, glass, returned;
    cin >> left >> plastic >> glass >> returned;
    int64_t spent = glass - returned;
    int64_t liters = 0;

    if (spent <= plastic && left >= glass) {
        liters = (left - glass) / spent + 1;
        left -= liters * spent;
    }

    cout << liters + left / plastic << '\n';
}
