#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;

    if (size % 2 == 1) {
        cout << "-1\n";

        return 0;
    }

    for (int64_t number = 2; number <= size; number += 2) {
        cout << number << ' ' << number - 1 << ' ';
    }
}
