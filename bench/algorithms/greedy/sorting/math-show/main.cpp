#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t tasks, size, minutes;
    cin >> tasks >> size >> minutes;
    vector<int64_t> times = readInts(size);
    sort(times.begin(), times.end());
    int64_t whole = sumOf(times);
    int64_t best = 0;

    for (int64_t done = 0; done <= tasks && done * whole <= minutes; done++) {
        int64_t left = minutes - done * whole;
        int64_t points = done * (size + 1);

        for (int64_t time : times) {
            int64_t count = min(tasks - done, left / time);
            points += count;
            left -= count * time;
        }

        best = max(best, points);
    }

    cout << best << '\n';
}
