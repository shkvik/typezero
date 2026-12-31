#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, row, column;
    cin >> size >> row >> column;
    auto isMiddle = [&](int64_t place) {
        return place == size / 2 || place == size / 2 + 1;
    };

    cout << (isMiddle(row) && isMiddle(column) ? "NO" : "YES") << '\n';
}
