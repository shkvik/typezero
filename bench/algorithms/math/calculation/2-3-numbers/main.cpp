#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t from, to;
    cin >> from >> to;
    int64_t found = 0;

    for (int64_t twos = 1; twos <= to; twos *= 2) {
        for (int64_t value = twos; value <= to; value *= 3) {
            if (value >= from) {
                found++;
            }
        }
    }

    cout << found << '\n';
}
