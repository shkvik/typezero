#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t players;
    cin >> players;
    int64_t now = 1;
    int64_t later = 2;
    int64_t games = 0;

    while (later <= players) {
        now = exchange(later, now + later);
        games++;
    }

    cout << games << '\n';
}
