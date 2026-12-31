#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t place;
    cin >> place;
    place--;
    int64_t digits = 1;
    int64_t first = 1;

    while (place >= first * 9 * digits) {
        place -= first * 9 * digits;
        first *= 10;
        digits++;
    }

    cout << to_string(first + place / digits)[place % digits] << '\n';
}
