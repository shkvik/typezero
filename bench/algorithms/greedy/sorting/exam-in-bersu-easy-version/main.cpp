#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, total;
    cin >> size >> total;
    vector<int64_t> times = readInts(size);
    vector<int64_t> before;
    int64_t sum = 0;

    for (int64_t time : times) {
        sum += time;
        sort(before.rbegin(), before.rend());
        int64_t left = sum;
        int64_t count = 0;

        while (left > total) {
            left -= before[count];
            count++;
        }

        before.push_back(time);
        cout << count << ' ';
    }
}
