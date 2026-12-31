#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    vector<int64_t> minutes = readInts(5);
    vector<int64_t> wrong = readInts(5);
    int64_t good, bad;
    cin >> good >> bad;
    int64_t score = 100 * good - 50 * bad;

    for (int index = 0; index < 5; index++) {
        int64_t points = 500 * (index + 1);
        score += max(3 * points / 10, points - minutes[index] * points / 250 - 50 * wrong[index]);
    }

    cout << score << '\n';
}
