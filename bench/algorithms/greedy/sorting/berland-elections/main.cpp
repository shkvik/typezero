#include "../../../shared/shared.hpp"

using namespace std;

struct Race {
    vector<int64_t> votes;
    vector<int64_t> times;
    int64_t seats;
    int64_t left;

    // 1 for a sure seat, 2 for a possible one, 3 for none.
    int64_t outcome(size_t own) const {
        int64_t most = votes[own] + left;
        int64_t above = 0;
        vector<int64_t> needs;

        for (size_t other = 0; other < votes.size(); other++) {
            if (other == own) {
                continue;
            }

            bool isEarlier = times[other] < times[own];

            if (votes[other] > most || (votes[other] == most && (left > 0 || isEarlier))) {
                above++;
            }

            int64_t gap = votes[own] - votes[other];
            needs.push_back(gap < 0 || (gap == 0 && isEarlier) ? 0 : gap + 1);
        }
        if (most == 0 || above >= seats) {
            return 3;
        }
        if (votes[own] == 0) {
            return 2;
        }

        sort(needs.begin(), needs.end());
        int64_t rest = left;
        int64_t passed = 0;

        for (int64_t need : needs) {
            if (need > rest) {
                break;
            }

            rest -= need;
            passed++;
        }

        return passed >= seats ? 2 : 1;
    }
};

int main() {
    int64_t size, seats, citizens, voted;
    cin >> size >> seats >> citizens >> voted;
    Race race{vector<int64_t>(size), vector<int64_t>(size), seats, citizens - voted};

    for (int64_t time = 0; time < voted; time++) {
        int64_t candidate;
        cin >> candidate;
        race.votes[candidate - 1]++;
        race.times[candidate - 1] = time;
    }

    for (int64_t own = 0; own < size; own++) {
        cout << race.outcome(own) << ' ';
    }
}
