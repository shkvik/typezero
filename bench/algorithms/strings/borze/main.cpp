#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string code;
    cin >> code;

    for (size_t place = 0; place < code.size(); place++) {
        if (code[place] == '.') {
            cout << 0;
        } else {
            cout << (code[++place] == '.' ? 1 : 2);
        }
    }

    cout << '\n';
}
