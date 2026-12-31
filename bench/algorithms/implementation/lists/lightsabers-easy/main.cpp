#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t count, colors;
    cin >> count >> colors;
    vector<int64_t> knights = readInts(count);
    vector<int64_t> wanted = readInts(colors);
    int64_t size = sumOf(wanted);
    bool isPossible = false;

    for (int64_t start = 0; start + size <= count; start++) {
        vector<int64_t> counts(colors);

        for (int64_t place = start; place < start + size; place++) {
            counts[knights[place] - 1]++;
        }

        isPossible |= counts == wanted;
    }

    cout << (isPossible ? "YES" : "NO") << '\n';
}
