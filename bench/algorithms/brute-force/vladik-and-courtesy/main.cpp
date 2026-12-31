#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t own, other;
    cin >> own >> other;
    int64_t count = 1;

    while (own >= count) {
        own -= count;
        swap(own, other);
        count++;
    }

    cout << (count % 2 == 1 ? "Vladik" : "Valera") << '\n';
}
