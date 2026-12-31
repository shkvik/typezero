#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t a, b, c;
    cin >> a >> b >> c;

    while (c > 0 && c % b != 0) {
        c -= a;
    }

    cout << (c >= 0 ? "Yes" : "No") << '\n';
}
