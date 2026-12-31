#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

struct Counting {
    // The run of ones that is needed and the ones that there can be at all.
    int64_t block;
    int64_t most;
    Factorials factorials;

    int64_t shortRuns(int64_t ones, int64_t zeros) const {
        int64_t ways = 0;

        for (int64_t over = 0; over <= zeros && over * block <= ones; over++) {
            int64_t rest = ones - over * block + zeros - 1;
            int64_t part = factorials.choose(zeros, over) * factorials.choose(rest, zeros - 1) % modulo;
            ways += over % 2 == 0 ? part : modulo - part;
        }

        return ways % modulo;
    }

    int64_t withRun(int64_t period, int64_t times) const {
        int64_t total = 0;

        for (int64_t ones = 0; ones <= period && ones * times <= most; ones++) {
            if (ones == period) {
                total++;
                continue;
            }

            int64_t zeros = period - ones;
            int64_t marked = period * power(zeros, modulo - 2, modulo) % modulo;
            total += factorials.choose(period, ones) - marked * shortRuns(ones, zeros) % modulo + modulo;
        }

        return total % modulo;
    }
};

int main() {
    int64_t length, block, added;
    cin >> length >> block >> added;
    Counting counting = {block, block + added, Factorials(2 * length + 1, modulo)};
    int64_t total = 0;

    for (int64_t period = 1; period <= length; period++) {
        if (length % period != 0) {
            continue;
        }

        int64_t times = length / period;
        int64_t turns = 0;

        for (int64_t turn = 1; turn <= times; turn++) {
            turns += gcd(turn, times) == 1 ? 1 : 0;
        }

        total = (total + counting.withRun(period, times) * turns) % modulo;
    }

    cout << total * power(length, modulo - 2, modulo) % modulo << '\n';
}
