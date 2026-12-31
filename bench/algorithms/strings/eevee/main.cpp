#include "../../shared/shared.hpp"

using namespace std;

const vector<string> kinds = {"vaporeon", "jolteon", "flareon", "espeon",
                              "umbreon",  "leafeon", "glaceon", "sylveon"};

int main() {
    int64_t size;
    string pattern;
    cin >> size >> pattern;

    for (const string& kind : kinds) {
        bool fits = ssize(kind) == size;

        for (int64_t index = 0; fits && index < size; index++) {
            fits = pattern[index] == '.' || pattern[index] == kind[index];
        }
        if (fits) {
            cout << kind << '\n';

            return 0;
        }
    }
}
