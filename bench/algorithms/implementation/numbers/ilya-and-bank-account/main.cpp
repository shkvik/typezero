#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t state;
    cin >> state;
    cout << max({state, state / 10, state / 100 * 10 + state % 10}) << '\n';
}
