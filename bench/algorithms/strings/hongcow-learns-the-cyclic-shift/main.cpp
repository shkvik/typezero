#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string word;
    cin >> word;
    unordered_set<string> shifts;

    for (size_t shift = 0; shift < word.size(); shift++) {
        shifts.insert(word.substr(shift) + word.substr(0, shift));
    }

    cout << shifts.size() << '\n';
}
