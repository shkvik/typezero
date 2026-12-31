#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t players, a, b;
    cin >> players >> a >> b;
    int64_t chance = a * power(b, modulo - 2, modulo) % modulo;
    int64_t rest = (modulo + 1 - chance) % modulo;
    vector<int64_t> wins = {1};
    vector<int64_t> losses = {1};

    for (int64_t index = 0; index < players; index++) {
        wins.push_back(wins[index] * chance % modulo);
        losses.push_back(losses[index] * rest % modulo);
    }

    // The chance that some players of a size are weaker than all the others.
    vector<int64_t> above(players + 1);
    vector<int64_t> strong = {1};
    vector<int64_t> games = {0};
    above[0] = 1;

    for (int64_t size = 1; size <= players; size++) {
        vector<int64_t> later(players + 1);
        later[0] = 1;

        for (int64_t top = 1; top <= size; top++) {
            later[top] = (above[top] * wins[top] + above[top - 1] * losses[size - top]) % modulo;
        }

        above = later;
        int64_t weak = 0;
        int64_t sum = 0;

        for (int64_t top = 1; top < size; top++) {
            int64_t share = strong[top] * above[top] % modulo;
            int64_t played = top * (size - top) + top * (top - 1) / 2;
            weak = (weak + share) % modulo;
            sum = (sum + share * ((played + games[top] + games[size - top]) % modulo)) % modulo;
        }

        int64_t whole = (modulo + 1 - weak) % modulo;
        strong.push_back(whole);
        sum = (sum + whole * (size * (size - 1) / 2)) % modulo;
        games.push_back(size == 1 ? 0 : sum * power(weak, modulo - 2, modulo) % modulo);
    }

    cout << games[players] << '\n';
}
