#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t days, wanted;
    cin >> days >> wanted;
    int64_t stock = 0;
    int64_t given = 0;

    for (int64_t day = 1; day <= days; day++) {
        int64_t candies;
        cin >> candies;
        stock += candies;
        int64_t part = min<int64_t>(8, stock);
        stock -= part;
        given += part;

        if (given >= wanted) {
            cout << day << '\n';

            return 0;
        }
    }

    cout << "-1\n";
}
