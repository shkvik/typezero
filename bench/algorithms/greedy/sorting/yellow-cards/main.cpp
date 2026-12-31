#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t first, second, most1, most2, cards;
    cin >> first >> second >> most1 >> most2 >> cards;
    int64_t spare = first * (most1 - 1) + second * (most2 - 1);

    if (most1 > most2) {
        swap(first, second);
        swap(most1, most2);
    }

    int64_t one = min(first, cards / most1);
    int64_t other = min(second, (cards - one * most1) / most2);
    cout << max<int64_t>(0, cards - spare) << ' ' << one + other << '\n';
}
