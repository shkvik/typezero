#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t duration, ready, rate;
    cin >> duration >> ready >> rate;
    int64_t starts = 0;

    while (ready < duration) {
        ready *= rate;
        starts++;
    }

    cout << starts << '\n';
}
