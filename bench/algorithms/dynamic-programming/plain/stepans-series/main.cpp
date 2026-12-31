#include "../../../shared/shared.hpp"

using namespace std;

size_t longest(const string& marks) {
    size_t most = 0;
    size_t run = 0;

    for (char mark : marks) {
        run = mark == 'N' ? run + 1 : 0;
        most = max(most, run);
    }

    return most;
}

int main() {
    size_t size, wanted;
    string text;
    cin >> size >> wanted >> text;
    bool canBe = false;

    for (size_t start = 0; start + wanted <= size; start++) {
        string marks = text;

        if (text.substr(start, wanted).contains('Y')) {
            continue;
        }

        fill(marks.begin() + start, marks.begin() + start + wanted, 'N');
        canBe = canBe || longest(marks) == wanted;
    }

    cout << (canBe ? "YES" : "NO") << '\n';
}
