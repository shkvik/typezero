#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string stones, colors;
    cin >> stones >> colors;
    size_t place = 0;

    for (char color : colors) {
        if (stones[place] == color) {
            place++;
        }
    }

    cout << place + 1 << '\n';
}
