#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t length;
    cin >> length;

    if (length < 3) {
        cout << "-1\n";
    } else if (length == 3) {
        cout << "210\n";
    } else {
        cout << '1' << string(length - 4, '0') << setw(3) << setfill('0') << 210 - power(10, length - 1, 210)
             << '\n';
    }
}
