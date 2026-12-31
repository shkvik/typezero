#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t boxes, delegations, build, demolish;
    cin >> boxes >> delegations >> build >> demolish;
    int64_t extra = boxes % delegations;
    cout << min(extra * demolish, (delegations - extra) * build) << '\n';
}
