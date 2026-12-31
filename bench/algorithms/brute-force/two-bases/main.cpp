#include "../../shared/shared.hpp"

using namespace std;

int64_t readNumber() {
    int64_t size, base;
    cin >> size >> base;
    int64_t value = 0;

    for (int64_t digit : readInts(size)) {
        value = value * base + digit;
    }

    return value;
}

int main() {
    int64_t x = readNumber();
    int64_t y = readNumber();
    cout << (x < y ? '<' : x > y ? '>' : '=') << '\n';
}
