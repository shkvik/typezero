#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string top, bottom;
    cin >> top >> bottom;
    int before = 0;
    int figures = 0;

    for (size_t index = 0; index < top.size(); index++) {
        int now = (top[index] == '0' ? 1 : 0) + (bottom[index] == '0' ? 1 : 0);

        if (before + now >= 3) {
            figures++;
            before = before + now - 3;
        } else {
            before = now;
        }
    }

    cout << figures << '\n';
}
