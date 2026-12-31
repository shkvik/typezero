#include "../../../shared/shared.hpp"

using namespace std;

bool isLeap(int64_t year) {
    return year % 400 == 0 || (year % 4 == 0 && year % 100 != 0);
}

int main() {
    int64_t start;
    cin >> start;
    int64_t year = start;
    int64_t shift = 0;

    while (year == start || shift != 0 || isLeap(year) != isLeap(start)) {
        shift = (shift + (isLeap(year) ? 2 : 1)) % 7;
        year++;
    }

    cout << year << '\n';
}
