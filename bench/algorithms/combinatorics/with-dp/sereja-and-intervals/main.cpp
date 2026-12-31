#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t intervals, places, favourite;
    cin >> intervals >> places >> favourite;

    if (intervals > places) {
        cout << "0\n";

        return 0;
    }

    // The ways to open and close so many intervals up to each place.
    vector<vector<int64_t>> states(intervals + 1, vector<int64_t>(intervals + 1));
    states[0][0] = 1;

    for (int64_t place = 1; place <= places; place++) {
        for (int64_t opened = intervals; opened >= 0; opened--) {
            for (int64_t closed = opened; closed >= 0; closed--) {
                int64_t own = 0;

                if (opened > 0) {
                    own += states[opened - 1][closed] + at(states[opened - 1], closed - 1);
                }
                if (place != favourite) {
                    own += states[opened][closed] + at(states[opened], closed - 1);
                }

                states[opened][closed] = own % modulo;
            }
        }
    }

    int64_t result = states[intervals][intervals];

    for (int64_t factor = 2; factor <= intervals; factor++) {
        result = result * factor % modulo;
    }

    cout << result << '\n';
}
