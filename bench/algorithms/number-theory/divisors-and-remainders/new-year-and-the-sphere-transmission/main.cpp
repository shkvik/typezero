#include "../../../shared/shared.hpp"

using namespace std;

int64_t valueOf(int64_t people, int64_t step) {
    int64_t touched = people / step;

    return touched * (2 + (touched - 1) * step) / 2;
}

int main() {
    int64_t people;
    cin >> people;
    set<int64_t> values;

    for (int64_t step = 1; step * step <= people; step++) {
        if (people % step == 0) {
            values.insert(valueOf(people, step));
            values.insert(valueOf(people, people / step));
        }
    }

    for (int64_t value : values) {
        cout << value << ' ';
    }
}
