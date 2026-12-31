#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t left, one, other;
    cin >> left >> one >> other;
    one--;
    other--;
    int64_t round = 0;

    while (one != other) {
        one /= 2;
        other /= 2;
        left /= 2;
        round++;
    }

    cout << (left == 1 ? "Final!" : to_string(round)) << '\n';
}
