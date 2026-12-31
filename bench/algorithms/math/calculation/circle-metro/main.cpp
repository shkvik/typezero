#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t stations, daniel, x, vlad, y;
    cin >> stations >> daniel >> x >> vlad >> y;
    bool isMet = false;

    while (daniel != x && vlad != y) {
        daniel = daniel == stations ? 1 : daniel + 1;
        vlad = vlad == 1 ? stations : vlad - 1;
        isMet |= daniel == vlad;
    }

    cout << (isMet ? "YES" : "NO") << '\n';
}
