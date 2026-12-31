#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t songs, duration;
    cin >> songs >> duration;
    int64_t singing = sumOf(readInts(songs));
    cout << (singing + 10 * (songs - 1) > duration ? -1 : (duration - singing) / 5) << '\n';
}
