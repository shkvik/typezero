#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t start, period, time;
    cin >> start >> period >> time;
    int64_t passed = time - start;
    cout << (passed == 0 || (passed >= period && passed % period <= 1) ? "YES" : "NO") << '\n';
}
