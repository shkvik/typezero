#include "../../shared/shared.hpp"

using namespace std;

int64_t pairs(const string& text) {
    int64_t count = 0;

    for (size_t place = text.find("VK"); place != string::npos; place = text.find("VK", place + 2)) {
        count++;
    }

    return count;
}

int main() {
    string letters;
    cin >> letters;
    int64_t best = pairs(letters);

    for (size_t index = 0; index < letters.size(); index++) {
        string changed = letters;
        changed[index] = letters[index] == 'V' ? 'K' : 'V';
        best = max(best, pairs(changed));
    }

    cout << best << '\n';
}
