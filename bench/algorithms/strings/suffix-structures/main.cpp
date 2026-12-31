#include "../../shared/shared.hpp"

using namespace std;

bool isPart(const string& word, const string& part) {
    size_t place = 0;

    for (char letter : word) {
        if (place < part.size() && letter == part[place]) {
            place++;
        }
    }

    return place == part.size();
}

int main() {
    string from, to;
    cin >> from >> to;
    map<char, int64_t> counts;

    for (char letter : from) {
        counts[letter]++;
    }

    bool isEnough = true;

    for (char letter : to) {
        isEnough &= counts[letter]-- > 0;
    }
    if (!isEnough) {
        cout << "need tree\n";
    } else if (from.size() == to.size()) {
        cout << "array\n";
    } else {
        cout << (isPart(from, to) ? "automaton" : "both") << '\n';
    }
}
