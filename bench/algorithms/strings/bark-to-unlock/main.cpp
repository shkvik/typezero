#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string password;
    int64_t count;
    cin >> password >> count;
    bool whole = false;
    bool first = false;
    bool second = false;

    for (const string& word : readList<string>(count)) {
        whole |= word == password;
        first |= word[1] == password[0];
        second |= word[0] == password[1];
    }

    cout << (whole || (first && second) ? "YES" : "NO") << '\n';
}
