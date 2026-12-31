#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    size--;
    int64_t roots = 0;

    for (int64_t number = 1; number <= size; number++) {
        if (gcd(number, size) == 1) {
            roots++;
        }
    }

    cout << roots << '\n';
}
