#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t step, hours, minutes;
    cin >> step >> hours >> minutes;
    int64_t time = hours * 60 + minutes;
    int64_t presses = 0;

    while (time / 60 % 10 != 7 && time % 60 % 10 != 7) {
        time = (time - step + 1440) % 1440;
        presses++;
    }

    cout << presses << '\n';
}
