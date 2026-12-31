#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string hint;
    cin >> hint;
    set<char> letters;
    int64_t codes = 1;

    for (size_t index = 0; index < hint.size(); index++) {
        if (hint[index] == '?') {
            codes *= index == 0 ? 9 : 10;
        } else if (isupper(hint[index]) && !letters.contains(hint[index])) {
            codes *= index == 0 ? 9 : 10 - int64_t(letters.size());
            letters.insert(hint[index]);
        }
    }

    cout << codes << '\n';
}
