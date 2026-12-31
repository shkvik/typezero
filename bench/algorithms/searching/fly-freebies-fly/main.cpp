#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, span;
    cin >> size;
    vector<int64_t> times = readInts(size);
    cin >> span;
    int64_t most = 0;

    for (int64_t start : times) {
        most = max<int64_t>(most, ranges::count_if(times, [&](int64_t time) {
                                return time >= start && time <= start + span;
                            }));
    }

    cout << most << '\n';
}
