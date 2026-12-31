#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t sections, left, spare, room;
    cin >> sections >> left >> spare >> room;
    int64_t boxes = 0;

    while (left > 0) {
        int64_t used = min(sections - 1, spare);
        spare -= used;
        left -= (used + 1) * room;
        boxes++;
    }

    cout << boxes << '\n';
}
