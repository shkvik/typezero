#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t xp, yp, xv, yv;
    cin >> xp >> yp >> xv >> yv;
    cout << (xp + yp <= max(xv, yv) || (xp <= xv && yp <= yv) ? "Polycarp" : "Vasiliy") << '\n';
}
