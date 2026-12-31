#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, wanted;
    string letters;
    cin >> size >> wanted >> letters;
    sort(letters.begin(), letters.end());
    char last = 0;
    int64_t taken = 0;
    int64_t sum = 0;

    for (char letter : letters) {
        if (taken < wanted && letter - last >= 2) {
            last = letter;
            taken++;
            sum += letter - 'a' + 1;
        }
    }

    cout << (taken == wanted ? sum : -1) << '\n';
}
