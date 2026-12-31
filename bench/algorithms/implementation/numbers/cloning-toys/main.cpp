#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t copies, originals;
    cin >> copies >> originals;
    int64_t extra = copies - originals + 1;
    bool isPossible = originals > 0 && extra >= 0 && extra % 2 == 0 && (originals > 1 || extra == 0);
    cout << (isPossible ? "Yes" : "No") << '\n';
}
