#include "../../../shared/shared.hpp"

using namespace std;

struct Plant {
    int64_t first;
    int64_t cycle;
};

int64_t reach(int64_t from, int64_t to, int64_t times, int64_t more, int64_t modulo) {
    int64_t height = from;

    for (int64_t time = 1; time <= modulo; time++) {
        height = (height * times + more) % modulo;

        if (height == to) {
            return time;
        }
    }

    return 0;
}

Plant readPlant(int64_t modulo) {
    int64_t from, to, times, more;
    cin >> from >> to >> times >> more;

    return {reach(from, to, times, more, modulo), reach(to, to, times, more, modulo)};
}

int64_t meet(Plant xaniar, Plant abol, int64_t modulo) {
    if (xaniar.first == 0 || abol.first == 0) {
        return -1;
    }

    int64_t rounds = xaniar.cycle == 0 ? 0 : 2 * modulo;

    for (int64_t round = 0; round <= rounds; round++) {
        int64_t time = xaniar.first + round * xaniar.cycle;
        int64_t later = time - abol.first;

        if (later == 0 || (later > 0 && abol.cycle > 0 && later % abol.cycle == 0)) {
            return time;
        }
    }

    return -1;
}

int main() {
    int64_t modulo;
    cin >> modulo;
    Plant xaniar = readPlant(modulo);
    Plant abol = readPlant(modulo);
    cout << meet(xaniar, abol, modulo) << '\n';
}
