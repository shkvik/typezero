#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t hassocks;
    cin >> hassocks;
    cout << ((hassocks & (hassocks - 1)) == 0 ? "YES" : "NO") << '\n';
}
