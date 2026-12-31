#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t left, minutes;
    cin >> left >> minutes;
    int64_t messiness = 0;

    for (int64_t minute = 0; minute < minutes && left > 1; minute++) {
        messiness += 2 * left - 3;
        left -= 2;
    }

    cout << messiness << '\n';
}
