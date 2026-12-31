#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t players, bottles, towels;
    cin >> players >> bottles >> towels;
    cout << (players - 1) * (2 * bottles + 1) << ' ' << players * towels << '\n';
}
