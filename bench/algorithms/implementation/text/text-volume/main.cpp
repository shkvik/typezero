#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    int64_t most = 0;

    for (string word; cin >> word;) {
        most = max<int64_t>(most, ranges::count_if(word, [](char letter) { return isupper(letter); }));
    }

    cout << most << '\n';
}
