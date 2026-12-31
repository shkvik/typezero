#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t cats, away;
    cin >> cats >> away;
    cout << (away == 0 ? 1 : min(away, cats - away)) << '\n';
}
