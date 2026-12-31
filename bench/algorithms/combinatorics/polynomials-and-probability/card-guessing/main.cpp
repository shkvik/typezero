#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

vector<int64_t> squared(const vector<int64_t>& values) {
    vector<int64_t> result(values.size() * 2 - 1);

    for (size_t first = 0; first < values.size(); first++) {
        for (size_t second = 0; second < values.size(); second++) {
            result[first + second] = (result[first + second] + values[first] * values[second]) % modulo;
        }
    }

    return result;
}

int main() {
    int64_t suit, memory;
    cin >> suit >> memory;
    int64_t cards = 4 * suit;
    Factorials factorials(cards, modulo);
    vector<int64_t> smallest(cards + 1);

    for (int64_t least = 1; least <= suit; least++) {
        vector<int64_t> choices;

        for (int64_t taken = least; taken <= suit; taken++) {
            choices.push_back(factorials.choose(suit, taken));
        }

        vector<int64_t> ways = squared(squared(choices));

        for (size_t extra = 0; extra < ways.size(); extra++) {
            smallest[4 * least + extra] += ways[extra];
        }
    }

    int64_t total = 0;

    for (int64_t known = 0; known <= min(memory, cards - 1); known++) {
        int64_t inverse = power(factorials.choose(cards, known), modulo - 2, modulo);
        int64_t expected = smallest[known] % modulo * inverse % modulo;
        int64_t chance = (suit - expected + modulo) * power(cards - known, modulo - 2, modulo) % modulo;
        total = (total + chance * (known == memory ? cards - memory : 1)) % modulo;
    }

    cout << total << '\n';
}
