#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, seats;
    cin >> size >> seats;
    int64_t buses = 1;
    int64_t taken = 0;

    for (int64_t group : readInts(size)) {
        if (taken + group > seats) {
            buses++;
            taken = 0;
        }

        taken += group;
    }

    cout << buses << '\n';
}
