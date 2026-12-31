#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    string hamsters;
    cin >> size >> hamsters;
    int64_t extra = ranges::count(hamsters, 'X') - size / 2;
    int64_t left = abs(extra);
    cout << left << '\n';

    for (char& hamster : hamsters) {
        if (left > 0 && hamster == (extra > 0 ? 'X' : 'x')) {
            hamster = extra > 0 ? 'x' : 'X';
            left--;
        }
    }

    cout << hamsters << '\n';
}
