#include "../../shared/shared.hpp"

using namespace std;

struct Guess {
    string digits;
    int64_t bulls;
    int64_t cows;
};

bool fits(const string& secret, const Guess& guess) {
    int64_t bulls = 0;
    int64_t cows = 0;

    for (size_t place = 0; place < secret.size(); place++) {
        if (guess.digits[place] == secret[place]) {
            bulls++;
        } else if (guess.digits.contains(secret[place])) {
            cows++;
        }
    }

    return bulls == guess.bulls && cows == guess.cows;
}

int main() {
    int64_t count;
    cin >> count;
    vector<Guess> guesses(count);

    for (Guess& guess : guesses) {
        cin >> guess.digits >> guess.bulls >> guess.cows;
    }

    vector<string> secrets;

    for (int value = 0; value < 10000; value++) {
        string digits = to_string(value);
        string secret = string(4 - digits.size(), '0') + digits;
        bool isDifferent = set<char>(secret.begin(), secret.end()).size() == 4;

        if (isDifferent && ranges::all_of(guesses, [&](const Guess& guess) { return fits(secret, guess); })) {
            secrets.push_back(secret);
        }
    }
    if (secrets.empty()) {
        cout << "Incorrect data\n";
    } else {
        cout << (secrets.size() == 1 ? secrets[0] : "Need more data") << '\n';
    }
}
