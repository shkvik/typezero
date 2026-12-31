#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t problems, road;
    cin >> problems >> road;
    int64_t solved = 0;

    while (solved < problems && 5 * (solved + 1) * (solved + 2) / 2 <= 240 - road) {
        solved++;
    }

    cout << solved << '\n';
}
