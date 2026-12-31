#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

class Layers {
    Factorials factorials;
    map<array<int64_t, 3>, int64_t> known;

public:
    explicit Layers(int64_t towns) : factorials(towns, modulo) {}

    // The ways to link new towns with a layer where so many towns have one and two free ends.
    int64_t ways(int64_t news, int64_t ones, int64_t twos) {
        if (news < 0 || ones < 0 || twos < 0) {
            return 0;
        }
        if (news + ones + twos == 0) {
            return 1;
        }

        auto ready = known.find({news, ones, twos});

        if (ready != known.end()) {
            return ready->second;
        }

        int64_t result = 0;

        if (news > 0) {
            result += ones * ways(news - 1, ones - 1, twos);
            result += twos * ways(news - 1, ones + 1, twos - 1);
        } else if (ones > 0) {
            for (int64_t inner = 0; inner <= twos; inner++) {
                int64_t rest = ways(0, ones - 2, twos - inner);
                result = (result + factorials.arrange(twos, inner) * rest % modulo * (ones - 1)) % modulo;
            }
        } else {
            for (int64_t others = 2; others < twos; others++) {
                int64_t rings = factorials.arrange(twos - 1, others) * ((modulo + 1) / 2) % modulo;
                result = (result + rings * ways(0, 0, twos - 1 - others)) % modulo;
            }
        }

        return known[{news, ones, twos}] = result % modulo;
    }
};

int main() {
    int64_t towns;
    cin >> towns;
    vector<int64_t> sums = {0};

    for (int64_t degree : readInts(towns)) {
        sums.push_back(sums.back() + degree - 2);
    }

    Layers layers(towns);
    vector<vector<int64_t>> ways(towns + 1, vector<int64_t>(towns + 1));
    int64_t first = sums[1] + 2;

    if (first < towns) {
        ways[first + 1][first] = 1;
    }

    int64_t answer = 0;

    for (int64_t done = first + 1; done <= towns; done++) {
        for (int64_t last = 1; last < done; last++) {
            int64_t own = ways[done][last];

            if (own == 0) {
                continue;
            }

            int64_t twos = sums[done] - sums[done - last];

            if (done == towns) {
                answer = (answer + own * layers.ways(0, last - twos, twos)) % modulo;
            }

            for (int64_t news = 1; done + news <= towns; news++) {
                int64_t& cell = ways[done + news][news];
                cell = (cell + own * layers.ways(news, last - twos, twos)) % modulo;
            }
        }
    }

    cout << answer << '\n';
}
