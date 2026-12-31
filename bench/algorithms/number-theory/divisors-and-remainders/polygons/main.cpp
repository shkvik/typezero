#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t most, polygons;
    cin >> most >> polygons;

    if (polygons == 1) {
        cout << "3\n";

        return 0;
    }

    vector<int64_t> totient(most + 1);
    iota(totient.begin(), totient.end(), 0);

    for (int64_t number = 2; number <= most; number++) {
        if (totient[number] != number) {
            continue;
        }

        for (int64_t other = number; other <= most; other += number) {
            totient[other] -= totient[other] / number;
        }
    }

    sort(totient.begin() + 3, totient.end());
    cout << accumulate(totient.begin() + 3, totient.begin() + 3 + polygons, int64_t(2)) << '\n';
}
