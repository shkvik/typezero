#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    string canvas;
    cin >> size >> canvas;
    canvas = '?' + canvas + '?';
    bool isWrong = false;
    bool isFree = false;

    for (int64_t index = 1; index <= size; index++) {
        char before = canvas[index - 1];
        char after = canvas[index + 1];

        if (canvas[index] != '?') {
            isWrong |= canvas[index] == before;
        } else {
            isFree |= before == after || before == '?' || after == '?';
        }
    }

    cout << (!isWrong && isFree ? "Yes" : "No") << '\n';
}
