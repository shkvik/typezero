#include "../../shared/shared.hpp"

using namespace std;

constexpr int64_t never = 1'000'000'000;

// The smallest value among those pushed for the last "width" places.
class Window {
    int64_t width;
    deque<pair<int64_t, int64_t>> values;

public:
    explicit Window(int64_t width) : width(width) {}

    void push(int64_t place, int64_t value) {
        while (!values.empty() && values.back().second >= value) {
            values.pop_back();
        }

        values.emplace_back(place, value);

        while (values.front().first < place - width) {
            values.pop_front();
        }
    }

    int64_t smallest() const {
        return values.front().second;
    }
};

int main() {
    int64_t size, periods;
    cin >> size >> periods;
    vector<int64_t> best(size + 1, never);
    best[0] = 0;

    for (int64_t period = 0; period < periods; period++) {
        int64_t from, to;
        cin >> from >> to;
        vector<int64_t> following = best;
        Window twice(to - from);
        Window once(to - from);

        for (int64_t place = 0; place <= min(size, to); place++) {
            twice.push(place, best[place]);
            following[place] = min(following[place], twice.smallest() + 2);
        }

        for (int64_t place = to; place >= 0; place--) {
            int64_t other = to - place;
            once.push(other, other <= size ? best[other] : never);

            if (place <= size) {
                following[place] = min(following[place], once.smallest() + 1);
            }
        }

        best = following;
    }
    if (best[size] >= never) {
        cout << "Hungry\n";
    } else {
        cout << "Full\n" << best[size] << '\n';
    }
}
