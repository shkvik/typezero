#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t employees;
    cin >> employees;
    int64_t ways = 0;

    for (int64_t leaders = 1; leaders < employees; leaders++) {
        if (employees % leaders == 0) {
            ways++;
        }
    }

    cout << ways << '\n';
}
