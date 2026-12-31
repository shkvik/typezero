#include "../../../shared/shared.hpp"

using namespace std;

int64_t pairsIn(int64_t maps) {
    return maps * (maps - 1) / 2;
}

int64_t triplesIn(int64_t maps) {
    return maps * (maps - 1) * (maps - 2) / 6;
}

int main() {
    int64_t maps;
    double chance;
    cin >> maps >> chance;
    int64_t wanted = llround(chance * 10'000);
    int64_t studied = 0;

    while (true) {
        int64_t other = maps - studied;
        int64_t good = 2 * triplesIn(studied) + 2 * pairsIn(studied) * other + studied * pairsIn(other);

        if (good * 10'000 >= 2 * triplesIn(maps) * wanted) {
            break;
        }

        studied++;
    }

    cout << studied << '\n';
}
