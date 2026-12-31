#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, jump;
    string cells;
    cin >> size >> jump >> cells;
    auto [place, to] = minmax({cells.find('G'), cells.find('T')});
    size_t now = place;

    while (now < to && cells[now] != '#') {
        now += jump;
    }

    cout << (now == to ? "YES" : "NO") << '\n';
}
