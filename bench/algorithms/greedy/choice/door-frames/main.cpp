#include "../../../shared/shared.hpp"

using namespace std;

struct Door {
    int64_t length;
    int64_t tall;
    int64_t wide;

    int64_t bars(int64_t talls, int64_t wides) const {
        if (talls == 0 && wides == 0) {
            return 0;
        }

        int64_t best = 6;

        for (int64_t a = 0; a <= talls; a++) {
            for (int64_t b = 0; b <= wides; b++) {
                if (a + b > 0 && a * tall + b * wide <= length) {
                    best = min(best, 1 + bars(talls - a, wides - b));
                }
            }
        }

        return best;
    }
};

int main() {
    Door door;
    cin >> door.length >> door.tall >> door.wide;
    cout << door.bars(4, 2) << '\n';
}
