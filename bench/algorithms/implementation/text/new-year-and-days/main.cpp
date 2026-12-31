#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t number;
    string of, unit;
    cin >> number >> of >> unit;

    if (unit == "week") {
        cout << (number == 5 || number == 6 ? 53 : 52) << '\n';
    } else {
        cout << (number == 31 ? 7 : number == 30 ? 11 : 12) << '\n';
    }
}
