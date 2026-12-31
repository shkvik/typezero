#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t end, from, to, tramPace, ownPace, place, step;
    cin >> end >> from >> to >> tramPace >> ownPace >> place >> step;
    int64_t wanted = to > from ? 1 : -1;
    int64_t meters = 0;

    while (place != from || step != wanted) {
        if (place + step < 0 || place + step > end) {
            step = -step;

            if (place == from && step == wanted) {
                break;
            }
        }

        place += step;
        meters++;
    }

    int64_t distance = abs(from - to);
    cout << min(distance * ownPace, (meters + distance) * tramPace) << '\n';
}
