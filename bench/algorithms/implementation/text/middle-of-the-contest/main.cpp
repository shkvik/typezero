#include "../../../shared/shared.hpp"

using namespace std;

int64_t readMinutes() {
    int64_t hours, minutes;
    char colon;
    cin >> hours >> colon >> minutes;

    return hours * 60 + minutes;
}

int main() {
    int64_t middle = (readMinutes() + readMinutes()) / 2;
    cout << setfill('0') << setw(2) << middle / 60 << ':' << setw(2) << middle % 60 << '\n';
}
