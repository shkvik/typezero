#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string keys;

    for (const string& row : readList<string>(3)) {
        keys += row;
    }

    cout << (string(keys.rbegin(), keys.rend()) == keys ? "YES" : "NO") << '\n';
}
