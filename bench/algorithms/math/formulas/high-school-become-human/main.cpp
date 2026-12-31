#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    double x, y;
    cin >> x >> y;

    if (x == y || (min(x, y) == 2 && max(x, y) == 4)) {
        cout << "=\n";
    } else {
        cout << (y * log(x) < x * log(y) ? "<" : ">") << '\n';
    }
}
