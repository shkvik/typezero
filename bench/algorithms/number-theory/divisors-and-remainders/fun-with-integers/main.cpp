#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t limit;
    cin >> limit;
    int64_t score = 0;

    for (int64_t factor = 2; 2 * factor <= limit; factor++) {
        score += factor * (limit / factor - 1);
    }

    cout << 4 * score << '\n';
}
