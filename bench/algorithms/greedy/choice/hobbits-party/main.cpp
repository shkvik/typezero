#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t hobbits;
    cin >> hobbits;
    int64_t days = 1;

    while (days * (days + 1) / 2 <= hobbits) {
        days++;
    }

    vector<vector<int64_t>> guests(days);
    int64_t hobbit = 1;

    for (int64_t first = 0; first < days; first++) {
        for (int64_t second = first + 1; second < days; second++) {
            guests[first].push_back(hobbit);
            guests[second].push_back(hobbit);
            hobbit++;
        }
    }

    cout << days << '\n';

    for (const vector<int64_t>& list : guests) {
        for (int64_t own : list) {
            cout << own << ' ';
        }

        cout << '\n';
    }
}
