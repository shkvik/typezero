#include "../../shared/shared.hpp"

using namespace std;

chrono::sys_days readDay() {
    int year;
    unsigned month, day;
    char colon;
    cin >> year >> colon >> month >> colon >> day;

    return chrono::year_month_day(chrono::year(year), chrono::month(month), chrono::day(day));
}

int main() {
    chrono::sys_days first = readDay();
    cout << abs((readDay() - first).count()) << '\n';
}
