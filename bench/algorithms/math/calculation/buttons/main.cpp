#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t buttons;
    cin >> buttons;
    int64_t pushes = 0;

    for (int64_t place = 1; place <= buttons; place++) {
        pushes += (buttons - place) * place + 1;
    }

    cout << pushes << '\n';
}
