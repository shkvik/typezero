#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> votes = readInts(size);
    int64_t bribed = 0;

    while (true) {
        auto rival = max_element(votes.begin() + 1, votes.end());

        if (votes[0] > *rival) {
            break;
        }

        (*rival)--;
        votes[0]++;
        bribed++;
    }

    cout << bribed << '\n';
}
