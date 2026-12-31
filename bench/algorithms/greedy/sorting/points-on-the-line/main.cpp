#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, diameter;
    cin >> size >> diameter;
    vector<int64_t> points = readInts(size);
    int64_t most = 0;

    for (int64_t low : points) {
        auto isKept = [&](int64_t point) {
            return point >= low && point <= low + diameter;
        };

        most = max<int64_t>(most, ranges::count_if(points, isKept));
    }

    cout << size - most << '\n';
}
