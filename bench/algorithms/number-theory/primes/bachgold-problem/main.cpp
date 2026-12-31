#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t number;
    cin >> number;
    int64_t count = number / 2;
    cout << count << '\n';

    for (int64_t index = 1; index < count; index++) {
        cout << "2 ";
    }

    cout << 2 + number % 2 << '\n';
}
