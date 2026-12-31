#include "../../../shared/shared.hpp"

using namespace std;

int64_t readMinutes() {
    int64_t hours, minutes;
    char colon;
    cin >> hours >> colon >> minutes;

    return hours * 60 + minutes;
}

int main() {
    int64_t now = readMinutes();
    int64_t time = (now - readMinutes() + 1440) % 1440;
    cout << setfill('0') << setw(2) << time / 60 << ':' << setw(2) << time % 60 << '\n';
}
