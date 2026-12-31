#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t farAway = 1000;

int main() {
    int64_t days;
    cin >> days;
    int64_t rest = 0;
    int64_t contest = farAway;
    int64_t sport = farAway;

    for (int64_t kind : readInts(days)) {
        int64_t laterContest = kind % 2 == 1 ? min(rest, sport) : farAway;
        int64_t laterSport = kind >= 2 ? min(rest, contest) : farAway;
        rest = min({rest, contest, sport}) + 1;
        contest = laterContest;
        sport = laterSport;
    }

    cout << min({rest, contest, sport}) << '\n';
}
