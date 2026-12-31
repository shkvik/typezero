#include "../../../shared/shared.hpp"

using namespace std;

int64_t shelvesFor(int64_t room) {
    return (sumOf(readInts(3)) + room - 1) / room;
}

int main() {
    int64_t needed = shelvesFor(5);
    needed += shelvesFor(10);
    int64_t shelves;
    cin >> shelves;
    cout << (needed <= shelves ? "YES" : "NO") << '\n';
}
