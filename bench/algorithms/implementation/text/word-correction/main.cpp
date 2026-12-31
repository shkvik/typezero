#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    string word;
    cin >> size >> word;
    string result;
    bool isVowel = false;

    for (char letter : word) {
        bool own = string("aeiouy").contains(letter);

        if (!own || !isVowel) {
            result += letter;
        }

        isVowel = own;
    }

    cout << result << '\n';
}
