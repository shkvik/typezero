#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    string level;
    cin >> size >> level;
    bool isGood = false;

    for (int64_t start = 0; start < size; start++) {
        for (int64_t step = 1; start + 4 * step < size; step++) {
            int64_t platforms = 0;

            for (int64_t index = 0; index < 5; index++) {
                platforms += level[start + index * step] == '*' ? 1 : 0;
            }

            isGood |= platforms == 5;
        }
    }

    cout << (isGood ? "yes" : "no") << '\n';
}
