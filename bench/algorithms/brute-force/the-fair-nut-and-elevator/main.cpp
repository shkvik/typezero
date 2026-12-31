#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t floors;
    cin >> floors;
    int64_t trips = 0;

    for (int64_t floor = 0; floor < floors; floor++) {
        int64_t people;
        cin >> people;
        trips += people * floor;
    }

    cout << 4 * trips << '\n';
}
