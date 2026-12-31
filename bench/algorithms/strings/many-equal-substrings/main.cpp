#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, count;
    string text;
    cin >> size >> count >> text;
    int64_t border = size - 1;

    while (text.substr(0, border) != text.substr(size - border)) {
        border--;
    }

    cout << text;

    for (int64_t index = 1; index < count; index++) {
        cout << text.substr(border);
    }

    cout << '\n';
}
