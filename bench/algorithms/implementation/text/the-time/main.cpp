#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t hours, minutes, passed;
    char colon;
    cin >> hours >> colon >> minutes >> passed;
    int64_t later = hours * 60 + minutes + passed;
    cout << setfill('0') << setw(2) << later / 60 % 24 << ':' << setw(2) << later % 60 << '\n';
}
