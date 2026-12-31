#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t year;
    cin >> year;
    int64_t unit = 1;

    while (unit * 10 <= year) {
        unit *= 10;
    }

    cout << (year / unit + 1) * unit - year << '\n';
}
