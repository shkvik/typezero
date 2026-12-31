#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    const string keys = "qwertyuiopasdfghjkl;zxcvbnm,./";
    char shift;
    string typed;
    cin >> shift >> typed;

    for (char& key : typed) {
        key = keys[keys.find(key) + (shift == 'R' ? -1 : 1)];
    }

    cout << typed << '\n';
}
