#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string text;
    cin >> text;
    size_t best = 0;

    for (size_t from = 0; from < text.size(); from++) {
        for (size_t size = 1; from + size <= text.size(); size++) {
            if (text.find(text.substr(from, size), from + 1) != string::npos) {
                best = max(best, size);
            }
        }
    }

    cout << best << '\n';
}
