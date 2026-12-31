#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t left;
    cin >> left;
    array<pair<int64_t, int64_t>, 3> limits;

    for (auto& [least, most] : limits) {
        cin >> least >> most;
        left -= least;
    }

    for (auto [least, most] : limits) {
        int64_t more = min(left, most - least);
        left -= more;
        cout << least + more << ' ';
    }
}
