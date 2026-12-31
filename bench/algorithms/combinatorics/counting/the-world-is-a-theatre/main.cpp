#include "../../../shared/shared.hpp"

using namespace std;

int64_t choose(int64_t all, int64_t taken) {
    if (taken > all) {
        return 0;
    }

    int64_t ways = 1;

    for (int64_t index = 1; index <= taken; index++) {
        ways = ways * (all - taken + index) / index;
    }

    return ways;
}

int main() {
    int64_t boys, girls, actors;
    cin >> boys >> girls >> actors;
    int64_t total = 0;

    for (int64_t taken = 4; taken < actors; taken++) {
        total += choose(boys, taken) * choose(girls, actors - taken);
    }

    cout << total << '\n';
}
