#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t apartments, inhabited;
    cin >> apartments >> inhabited;
    int64_t unsold = apartments - inhabited;
    cout << min({1L * unsold, inhabited, int64_t(1)}) << ' ' << min(2 * inhabited, unsold) << '\n';
}
