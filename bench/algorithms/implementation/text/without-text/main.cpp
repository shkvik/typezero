#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t answer = 0;

    for (char letter : readText()) {
        if (isupper(letter)) {
            answer += letter - 'A' + 1;
        } else if (islower(letter)) {
            answer -= letter - 'a' + 1;
        }
    }

    cout << answer << '\n';
}
