#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string word, other;
    cin >> word >> other;
    cout << (word == string(other.rbegin(), other.rend()) ? "YES" : "NO") << '\n';
}
