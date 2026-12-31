#include "../../../shared/shared.hpp"

using namespace std;

// The paths that go only down.
int64_t straight(int64_t total) {
    int64_t paths = 0;

    for (int64_t nodes = 1; nodes < 60; nodes++) {
        int64_t least = (int64_t(1) << nodes) - 1;

        if (least > total) {
            break;
        }

        int64_t rest = total % least;

        for (int64_t length = nodes - 1; length > 0; length--) {
            int64_t more = (int64_t(1) << length) - 1;

            if (rest >= more) {
                rest -= more;
            }
        }

        paths += rest == 0 ? 1 : 0;
    }

    return paths;
}

// The ways to take so many powers of two from both sides of the path that give the target.
int64_t choices(int64_t first, int64_t second, int64_t taken, int64_t target) {
    int64_t bits = max(first, second);

    if (target % 2 != 0 || target >> (bits + 1) != 0) {
        return 0;
    }

    vector<int64_t> calm(taken + 1);
    vector<int64_t> carried(taken + 1);
    calm[0] = 1;

    for (int64_t bit = 1; bit <= bits; bit++) {
        int64_t wanted = target >> bit & 1;
        int64_t most = (bit < first ? 1 : 0) + (bit < second ? 1 : 0);
        vector<int64_t> laterCalm(taken + 1);
        vector<int64_t> laterCarried(taken + 1);

        for (int64_t own = 0; own <= most; own++) {
            int64_t ways = own == 1 ? most : 1;
            const vector<int64_t>& source = own % 2 == wanted ? calm : carried;
            vector<int64_t>& goal = own == 0 || (own == 1 && wanted == 1) ? laterCalm : laterCarried;

            for (int64_t place = own; place <= taken; place++) {
                goal[place] += ways * source[place - own];
            }
        }

        calm = laterCalm;
        carried = laterCarried;
    }

    return calm[taken];
}

// The paths that go down to both sides.
int64_t bent(int64_t total) {
    int64_t paths = 0;

    for (int64_t second = 1; second < 52; second++) {
        for (int64_t first = 1; first < 52; first++) {
            int64_t rest = total - (int64_t(1) << second) + 1;
            int64_t share = (int64_t(2) << first) + (int64_t(2) << second) - 3;

            if (rest < share) {
                break;
            }

            for (int64_t taken = 0; taken <= first + second - 2; taken++) {
                paths += choices(first, second, taken, rest % share + taken);
            }
        }
    }

    return paths;
}

int main() {
    int64_t total;
    cin >> total;
    cout << straight(total) + bent(total) << '\n';
}
