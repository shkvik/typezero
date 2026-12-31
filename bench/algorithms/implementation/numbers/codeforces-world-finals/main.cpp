#include "../../../shared/shared.hpp"

using namespace std;

constexpr array<int64_t, 12> days = {31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31};

array<int64_t, 3> readDate() {
    array<int64_t, 3> date;
    char point;
    cin >> date[0] >> point >> date[1] >> point >> date[2];

    return date;
}

bool isAdult(int64_t day, int64_t month, int64_t year, int64_t now) {
    if (month > 12) {
        return false;
    }

    int64_t extra = month == 2 && year % 4 == 0 ? 1 : 0;

    return day <= days[month - 1] + extra && ((year + 18) * 12 + month) * 31 + day <= now;
}

int main() {
    array<int64_t, 3> finals = readDate();
    array<int64_t, 3> birth = readDate();
    int64_t now = (finals[2] * 12 + finals[1]) * 31 + finals[0];
    bool isPossible = false;
    sort(birth.begin(), birth.end());

    do {
        isPossible |= isAdult(birth[0], birth[1], birth[2], now);
    } while (next_permutation(birth.begin(), birth.end()));
    cout << (isPossible ? "YES" : "NO") << '\n';
}
