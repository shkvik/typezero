#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 51'123'987;

int main() {
    int64_t size;
    string letters;
    cin >> size >> letters;
    int64_t most = (size + 2) / 3;
    // The nearest place of each letter from every place on.
    array<vector<int64_t>, 3> nearest;

    for (int index = 0; index < 3; index++) {
        nearest[index] = vector<int64_t>(size + 1, size);

        for (int64_t place = size - 1; place >= 0; place--) {
            nearest[index][place] = letters[place] - 'a' == index ? place : nearest[index][place + 1];
        }
    }

    int64_t total = 0;
    // The ways to use so many letters a (the layer), b and c and to stand on a place.
    vector unused(most + 2, vector(most + 2, vector<int64_t>(size + 1)));
    vector layer = unused;
    layer[0][0][0] = 1;

    for (int64_t a = 0; a <= most; a++) {
        vector after = unused;

        for (int64_t b = 0; b <= most; b++) {
            for (int64_t c = 0; c <= most; c++) {
                bool isEven = a + b + c == size && max({a, b, c}) - min({a, b, c}) <= 1;

                for (int64_t place = 0; place < size; place++) {
                    int64_t ways = layer[b][c][place] % modulo;

                    if (ways == 0) {
                        continue;
                    }

                    total = (total + (isEven ? ways : 0)) % modulo;
                    after[b][c][nearest[0][place]] += ways;
                    layer[b + 1][c][nearest[1][place]] += ways;
                    layer[b][c + 1][nearest[2][place]] += ways;
                }
            }
        }

        layer = after;
    }

    cout << total << '\n';
}
