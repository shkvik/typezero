#include "../../../shared/shared.hpp"

using namespace std;

int64_t pairsIn(int64_t people) {
    return people * (people - 1) / 2;
}

int main() {
    int64_t people, teams;
    cin >> people >> teams;
    int64_t size = people / teams;
    int64_t extra = people % teams;
    int64_t least = extra * pairsIn(size + 1) + (teams - extra) * pairsIn(size);
    cout << least << ' ' << pairsIn(people - teams + 1) << '\n';
}
