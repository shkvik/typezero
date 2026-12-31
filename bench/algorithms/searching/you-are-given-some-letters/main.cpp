#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t a, b;
    cin >> a >> b;
    int64_t size = a + b;
    int64_t count = 0;

    for (int64_t first = 1; first <= size;) {
        int64_t times = size / first;
        int64_t last = size / times;
        int64_t leastA = (a + times) / (times + 1);
        int64_t leastB = (b + times) / (times + 1);
        int64_t mostA = a / times;
        int64_t mostB = b / times;

        if (leastA <= mostA && leastB <= mostB) {
            int64_t from = max(first, leastA + leastB);
            int64_t to = min(last, mostA + mostB);
            count += max<int64_t>(0, to - from + 1);
        }

        first = last + 1;
    }

    cout << count << '\n';
}
