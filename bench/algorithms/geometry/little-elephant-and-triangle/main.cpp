#include "../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

// The starts of all the lines along one side that go so many equal steps, by the step.
int64_t startsOf(int64_t size, int64_t step) {
    int64_t lines = size / step;

    return lines * (size + 1) - step * lines * (lines + 1) / 2;
}

int main() {
    int64_t width, height;
    cin >> width >> height;
    // The points by the parity of both coordinates: the area of a triangle depends only on it.
    array<int64_t, 4> classes;

    for (int kind = 0; kind < 4; kind++) {
        classes[kind] = (width + 2 - kind / 2) / 2 * ((height + 2 - kind % 2) / 2) % modulo;
    }

    int64_t total = 0;

    for (int a = 0; a < 4; a++) {
        for (int b = 0; b < 4; b++) {
            for (int c = 0; c < 4; c++) {
                int area = (b / 2 - a / 2) * (c % 2 - a % 2) - (c / 2 - a / 2) * (b % 2 - a % 2);

                if (area % 2 == 0) {
                    total = (total + classes[a] * classes[b] % modulo * classes[c]) % modulo;
                }
            }
        }
    }

    int64_t most = max(width, height);
    int64_t inside = 0;
    vector<int64_t> totient(most + 1);
    iota(totient.begin(), totient.end(), 0);

    for (int64_t step = 1; step <= most; step++) {
        for (int64_t multiple = 2 * step; multiple <= most; multiple += step) {
            totient[multiple] -= totient[step];
        }

        int64_t wide = startsOf(width, step);
        int64_t high = startsOf(height, step);
        int64_t pairs = (2 * (wide * high % modulo) + wide * (height + 1) + high * (width + 1)) % modulo;
        inside = (inside + (step == 1 ? 0 : totient[step]) * pairs) % modulo;
    }

    // The triangles on one line are not counted.
    int64_t points = (width + 1) * (height + 1) % modulo;
    int64_t same = 3 * (points * (points - 1) % modulo) + points;
    cout << ((total - same - 6 * inside) % modulo + modulo) % modulo << '\n';
}
