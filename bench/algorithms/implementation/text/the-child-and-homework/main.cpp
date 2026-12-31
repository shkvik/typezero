#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    vector<int64_t> lengths;

    for (int index = 0; index < 4; index++) {
        lengths.push_back(ssize(readText()) - 2);
    }

    string great;

    for (int index = 0; index < 4; index++) {
        bool isShort = true;
        bool isLong = true;

        for (int other = 0; other < 4; other++) {
            if (other != index) {
                isShort &= lengths[other] >= 2 * lengths[index];
                isLong &= lengths[index] >= 2 * lengths[other];
            }
        }
        if (isShort || isLong) {
            great += "ABCD"[index];
        }
    }

    cout << (great.size() == 1 ? great : "C") << '\n';
}
