#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t hours, minutes;
    char colon;
    cin >> hours >> colon >> minutes;

    for (int64_t slept = 0;; slept++) {
        int64_t now = (hours * 60 + minutes + slept) % 1440;

        if (now / 60 == now % 10 * 10 + now % 60 / 10) {
            cout << slept << '\n';

            return 0;
        }
    }
}
