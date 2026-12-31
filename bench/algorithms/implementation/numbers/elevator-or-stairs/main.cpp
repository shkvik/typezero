#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t own, goal, elevator, stairsPace, liftPace, doors;
    cin >> own >> goal >> elevator >> stairsPace >> liftPace >> doors;
    int64_t stairs = abs(own - goal);
    int64_t waiting = abs(own - elevator);
    int64_t lift = (stairs + waiting) * liftPace + 3 * doors;
    cout << (lift <= stairs * stairsPace ? "YES" : "NO") << '\n';
}
