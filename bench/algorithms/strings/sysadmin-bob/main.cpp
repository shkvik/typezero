#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string text;
    cin >> text;
    vector<string> parts(1);

    for (char letter : text) {
        if (letter == '@') {
            parts.emplace_back();
        } else {
            parts.back() += letter;
        }
    }

    size_t last = parts.size() - 1;
    bool isGood = last > 0 && !parts[0].empty() && !parts[last].empty();
    string result = parts[0];

    for (size_t index = 1; index <= last; index++) {
        bool isMiddle = index < last;
        isGood &= !isMiddle || parts[index].size() >= 2;
        result += '@' + (isMiddle && isGood ? parts[index].insert(1, ",") : parts[index]);
    }

    cout << (isGood ? result : "No solution") << '\n';
}
