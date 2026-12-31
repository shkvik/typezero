#include "../../../shared/shared.hpp"

using namespace std;

int64_t pointsFor(const vector<int64_t>& scores, const vector<int64_t>& times, int64_t speed) {
    int64_t points = 0;
    int64_t passed = 0;

    for (size_t problem = 0; problem < scores.size(); problem++) {
        passed += times[problem];
        points += max<int64_t>(0, scores[problem] - speed * passed);
    }

    return points;
}

int main() {
    int64_t size, speed;
    cin >> size >> speed;
    vector<int64_t> scores = readInts(size);
    vector<int64_t> times = readInts(size);
    int64_t limak = pointsFor(scores, times, speed);
    reverse(scores.begin(), scores.end());
    reverse(times.begin(), times.end());
    int64_t radewoosh = pointsFor(scores, times, speed);
    cout << (limak == radewoosh ? "Tie" : limak > radewoosh ? "Limak" : "Radewoosh") << '\n';
}
