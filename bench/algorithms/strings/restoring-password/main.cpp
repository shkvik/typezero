#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string code;
    cin >> code;
    vector<string> digits = readList<string>(10);

    for (int place = 0; place < 80; place += 10) {
        cout << ranges::find(digits, code.substr(place, 10)) - digits.begin();
    }

    cout << '\n';
}
