#include "../../shared/shared.hpp"

using namespace std;

bool isBeautiful(int64_t year) {
    string digits = to_string(year);

    return set<char>(digits.begin(), digits.end()).size() == 4;
}

int main() {
    int64_t year;
    cin >> year;
    year++;

    while (!isBeautiful(year)) {
        year++;
    }

    cout << year << '\n';
}
