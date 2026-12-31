#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string name;
    cin >> name;
    size_t count = set<char>(name.begin(), name.end()).size();
    cout << (count % 2 == 0 ? "CHAT WITH HER!" : "IGNORE HIM!") << '\n';
}
