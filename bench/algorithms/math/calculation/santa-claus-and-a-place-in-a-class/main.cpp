#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t lanes, desks, number;
    cin >> lanes >> desks >> number;
    int64_t place = number - 1;
    cout << place / (2 * desks) + 1 << ' ' << place % (2 * desks) / 2 + 1 << ' ' << "LR"[place % 2] << '\n';
}
