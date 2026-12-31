#include "../../shared/shared.hpp"

using namespace std;

int64_t rootOf(int64_t value) {
    int64_t result = int64_t(sqrt(double(value)));

    while (result * result > value) {
        result--;
    }

    while ((result + 1) * (result + 1) <= value) {
        result++;
    }

    return result;
}

struct Table {
    int64_t whole;
    int64_t closed;
    int64_t wide;

    // The holes on the two other sides that give an obtuse angle with a hole on the first one.
    int64_t pairsWith(int64_t place) const {
        int64_t rest = whole - place;
        int64_t most = 3 * place * rest - 1;
        int64_t middle = rootOf(most);
        int64_t firstLow = place + closed + 1;
        int64_t firstHigh = min(place + wide, middle);
        int64_t secondLow = rest + closed + 1;
        int64_t secondHigh = rest + wide;
        int64_t full = min(firstHigh, most / secondHigh);
        int64_t found = max<int64_t>(0, full - firstLow + 1) * (secondHigh - secondLow + 1);

        for (int64_t first = max(firstLow, full + 1); first <= firstHigh; first++) {
            int64_t last = most / first;

            if (last < secondLow) {
                break;
            }

            found += last - secondLow + 1;
        }

        int64_t start = max(firstLow, middle + 1);

        for (int64_t second = secondLow; second <= min(middle, secondHigh); second++) {
            int64_t last = min(place + wide, most / second);

            if (last < start) {
                break;
            }

            found += last - start + 1;
        }

        return found;
    }
};

int main() {
    int64_t holes, closed;
    cin >> holes >> closed;
    Table table = {holes + 1, closed, holes - closed};
    int64_t total = 0;

    for (int64_t place = closed + 1; place <= min(table.wide, table.whole / 2); place++) {
        total += table.pairsWith(place) * (2 * place == table.whole ? 1 : 2);
    }

    cout << 3 * total << '\n';
}
