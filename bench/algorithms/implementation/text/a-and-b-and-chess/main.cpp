#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    map<char, int64_t> weights = {{'q', 9}, {'r', 5}, {'b', 3}, {'n', 3}, {'p', 1}};
    int64_t balance = 0;

    for (const string& row : readList<string>(8)) {
        for (char piece : row) {
            int64_t weight = weights[tolower(piece)];
            balance += isupper(piece) ? weight : -weight;
        }
    }

    cout << (balance > 0 ? "White" : balance < 0 ? "Black" : "Draw") << '\n';
}
