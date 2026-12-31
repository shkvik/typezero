#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t x, y, a, b;
    cin >> x >> y >> a >> b;
    vector<pair<int64_t, int64_t>> outcomes;

    for (int64_t vasya = a; vasya <= x; vasya++) {
        for (int64_t petya = b; petya <= min(y, vasya - 1); petya++) {
            outcomes.emplace_back(vasya, petya);
        }
    }

    cout << outcomes.size() << '\n';

    for (auto [vasya, petya] : outcomes) {
        cout << vasya << ' ' << petya << '\n';
    }
}
