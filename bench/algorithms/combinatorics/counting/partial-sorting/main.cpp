#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, modulo;
    cin >> size >> modulo;
    Factorials factorials(3 * size, modulo);
    int64_t one = factorials.of(size);
    int64_t two = factorials.of(2 * size);
    int64_t side = factorials.choose(2 * size, size) * one % modulo * two % modulo;
    int64_t cube = one * one % modulo * one % modulo;
    int64_t both = 0;

    for (int64_t middle = 0; middle <= size; middle++) {
        int64_t chosen = factorials.choose(size, middle);
        both = (both + chosen * chosen % modulo * factorials.choose(2 * size - middle, size)) % modulo;
    }

    int64_t second = 2 * side - both * cube % modulo;
    int64_t first = 2 * two - one;
    int64_t total = (3 * factorials.of(3 * size) - second - first - 1) % modulo;
    cout << (total + modulo) % modulo << '\n';
}
