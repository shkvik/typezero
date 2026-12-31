#include "../../../shared/shared.hpp"

using namespace std;

bool beats(const string& one, const string& other) {
    map<string, string> wins = {{"rock", "scissors"}, {"scissors", "paper"}, {"paper", "rock"}};

    return wins[one] == other;
}

int main() {
    string f, m, s;
    cin >> f >> m >> s;

    if (beats(f, m) && beats(f, s)) {
        cout << "F\n";
    } else if (beats(m, f) && beats(m, s)) {
        cout << "M\n";
    } else {
        cout << (beats(s, f) && beats(s, m) ? "S" : "?") << '\n';
    }
}
