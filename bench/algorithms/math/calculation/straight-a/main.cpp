#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, best;
    cin >> size >> best;
    vector<int64_t> marks = readInts(size);
    int64_t sum = accumulate(marks.begin(), marks.end(), 0LL);
    int64_t more = 0;

    while (2 * (sum + more * best) < (2 * best - 1) * (size + more)) {
        more++;
    }

    cout << more << '\n';
}
