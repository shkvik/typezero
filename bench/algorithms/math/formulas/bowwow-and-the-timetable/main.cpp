#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string time;
    cin >> time;

    if (time == "0") {
        cout << 0 << '\n';
    } else if (time.rfind('1') == 0) {
        cout << time.size() / 2 << '\n';
    } else {
        cout << (time.size() + 1) / 2 << '\n';
    }
}
