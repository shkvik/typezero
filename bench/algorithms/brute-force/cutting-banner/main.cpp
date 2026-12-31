#include "../../shared/shared.hpp"

using namespace std;

int main() {
    const string word = "CODEFORCES";
    string banner;
    cin >> banner;
    bool isPossible = false;

    for (size_t size = 0; size <= word.size() && banner.size() >= word.size(); size++) {
        if (banner.starts_with(word.substr(0, size)) && banner.ends_with(word.substr(size))) {
            isPossible = true;
        }
    }

    cout << (isPossible ? "YES" : "NO") << '\n';
}
