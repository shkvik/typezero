#include "../../../shared/shared.hpp"

using namespace std;

int64_t roundFrom(const vector<int64_t>& crushes, int64_t start) {
    int64_t person = start;

    for (int64_t calls = 1; calls <= ssize(crushes); calls++) {
        person = crushes[person] - 1;

        if (person == start) {
            return calls % 2 == 0 ? calls / 2 : calls;
        }
    }

    return -1;
}

int64_t smallestTime(const vector<int64_t>& crushes) {
    int64_t time = 1;

    for (int64_t person = 0; person < ssize(crushes); person++) {
        int64_t own = roundFrom(crushes, person);

        if (own < 0) {
            return -1;
        }

        time = lcm(time, own);
    }

    return time;
}

int main() {
    int64_t people;
    cin >> people;
    cout << smallestTime(readInts(people)) << '\n';
}
