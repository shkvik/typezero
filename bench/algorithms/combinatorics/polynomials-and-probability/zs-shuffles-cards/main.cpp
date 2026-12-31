#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t cards, jokers;
    cin >> cards >> jokers;
    vector<int64_t> inverses = {0, 1};
    int64_t harmonic = 1;

    for (int64_t index = 2; index <= max(cards, jokers + 1); index++) {
        inverses.push_back((modulo - modulo / index) * inverses[modulo % index] % modulo);

        if (index <= cards) {
            harmonic = (harmonic + inverses.back()) % modulo;
        }
    }

    int64_t draws = cards * inverses[jokers + 1] % modulo + 1;
    cout << draws * ((jokers * harmonic + 1) % modulo) % modulo << '\n';
}
