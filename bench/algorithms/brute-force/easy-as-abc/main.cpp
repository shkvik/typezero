#include "../../shared/shared.hpp"

using namespace std;

bool isNear(int one, int other) {
    return one != other && abs(one / 3 - other / 3) <= 1 && abs(one % 3 - other % 3) <= 1;
}

int main() {
    string first, second, third;
    cin >> first >> second >> third;
    string grid = first + second + third;
    string best = "ZZZ";

    for (int i = 0; i < 9; i++) {
        for (int j = 0; j < 9; j++) {
            for (int k = 0; k < 9; k++) {
                if (isNear(i, j) && isNear(j, k) && i != k) {
                    best = min(best, string{grid[i], grid[j], grid[k]});
                }
            }
        }
    }

    cout << best << '\n';
}
