#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t size, parity;
    cin >> size >> parity;
    // Bit 0 of a state is the parity of the paths, the others say if there is an odd vertex of each color.
    array<int64_t, 8> states = {1};
    int64_t arrows = 1;
    int64_t half = 0;

    for (int64_t painted : readInts(size)) {
        array<int64_t, 8> later = {};

        for (int state = 0; state < 8; state++) {
            for (int color = 0; color < 2; color++) {
                if (painted >= 0 && painted != color) {
                    continue;
                }

                int odd = (state ^ 1) | 2 << color;
                bool isMet = (state & 4 >> color) != 0;
                later[odd] = (later[odd] + states[state] * (isMet ? half : arrows)) % modulo;

                if (isMet) {
                    later[state] = (later[state] + states[state] * half) % modulo;
                }
            }
        }

        states = later;
        half = arrows;
        arrows = arrows * 2 % modulo;
    }

    cout << (states[parity] + states[parity + 2] + states[parity + 4] + states[parity + 6]) % modulo << '\n';
}
