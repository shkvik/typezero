#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t distance, reach, drive, walk, repair;
    cin >> distance >> reach >> drive >> walk >> repair;

    if (distance <= reach) {
        cout << distance * drive << '\n';
    } else if (repair + reach * drive >= reach * walk) {
        cout << reach * drive + (distance - reach) * walk << '\n';
    } else {
        int64_t parts = distance / reach;
        int64_t rest = distance % reach;
        int64_t whole = parts * reach * drive + (parts - 1) * repair;
        cout << whole + min(repair + rest * drive, rest * walk) << '\n';
    }
}
