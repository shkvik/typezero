#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t hour, minute;
    char colon;
    cin >> hour >> colon >> minute;

    do {
        int64_t time = (hour * 60 + minute + 1) % 1440;
        hour = time / 60;
        minute = time % 60;
    } while (hour != minute % 10 * 10 + minute / 10);
    cout << setfill('0') << setw(2) << hour << ':' << setw(2) << minute << '\n';
}
