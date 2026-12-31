#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t left;
    cin >> left;
    int64_t bills = 0;

    for (int64_t bill : {100, 20, 10, 5, 1}) {
        bills += left / bill;
        left %= bill;
    }

    cout << bills << '\n';
}
