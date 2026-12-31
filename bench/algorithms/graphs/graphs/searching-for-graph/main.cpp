#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int tests;
    cin >> tests;

    while (tests-- > 0) {
        int vertices, extra;
        cin >> vertices >> extra;
        int edges = 2 * vertices + extra;

        for (int first = 1; first <= vertices; first++) {
            for (int second = first + 1; second <= vertices && edges > 0; second++) {
                cout << first << ' ' << second << '\n';
                edges--;
            }
        }
    }
}
