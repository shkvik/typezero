#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t lights, count;
    cin >> lights >> count;
    vector<int64_t> buttons = readInts(count);

    for (int64_t light = 1; light <= lights; light++) {
        cout << *ranges::find_if(buttons, [&](int64_t button) { return button <= light; }) << ' ';
    }
}
