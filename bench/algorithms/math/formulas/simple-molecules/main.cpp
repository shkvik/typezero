#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t a, b, c;
    cin >> a >> b >> c;
    array<int64_t, 3> bonds = {a + b - c, b + c - a, a + c - b};

    if (ranges::any_of(bonds, [](int64_t bond) { return bond < 0 || bond % 2 != 0; })) {
        cout << "Impossible\n";
    } else {
        cout << bonds[0] / 2 << ' ' << bonds[1] / 2 << ' ' << bonds[2] / 2 << '\n';
    }
}
