#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t cells;
    cin >> cells;
    Factorials factorials(cells, modulo);
    int64_t games = 0;

    for (int64_t unused = cells % 2; 2 * unused <= cells; unused += 2) {
        int64_t letters = cells - unused;
        int64_t share = cells * power(letters, modulo - 2, modulo) % modulo;
        int64_t places = share * factorials.choose(letters, unused) % modulo;
        games = (games + 2 * (places * factorials.of(letters) % modulo)) % modulo;
    }

    cout << games << '\n';
}
