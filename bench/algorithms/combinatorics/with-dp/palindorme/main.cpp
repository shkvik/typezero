#include "../../../shared/shared.hpp"

using namespace std;

using Rows = vector<vector<int64_t>>;

struct Counting {
    int64_t modulo;
    Rows choose;
    vector<int64_t> twos = {1};
    // The sets of different words, all of the words and those where nothing can be made into a palindrome,
    // by their number and by the bits that they use.
    Rows different;
    Rows all;
    Rows strong;

    Counting(int64_t length, int64_t bits, int64_t modulo)
        : modulo(modulo), different(length + 1, vector<int64_t>(bits + 1)) {
        int64_t most = max(length, bits) + 1;
        choose = Rows(most + 1, vector<int64_t>(most + 1));
        all = different;
        strong = different;

        for (int64_t index = 0; index < most * most; index++) {
            twos.push_back(twos.back() * 2 % modulo);
        }

        for (int64_t row = 0; row <= most; row++) {
            choose[row][0] = 1;

            for (int64_t taken = 1; taken <= row; taken++) {
                choose[row][taken] = (choose[row - 1][taken - 1] + choose[row - 1][taken]) % modulo;
            }
        }
    }

    void fillAll() {
        for (size_t size = 0; size < all.size(); size++) {
            for (size_t used = 0; used < all[size].size(); used++) {
                for (size_t part = 0; part <= used; part++) {
                    int64_t ways = choose[used][part];
                    int64_t sign = (used - part) % 2 == 0 ? ways : modulo - ways;
                    int64_t falling = 1;

                    for (size_t index = 1; index <= size; index++) {
                        falling = falling * ((twos[part] - int64_t(index) + modulo) % modulo) % modulo;
                    }

                    different[size][used] = (different[size][used] + sign * falling) % modulo;
                    all[size][used] = (all[size][used] + sign * twos[part * size]) % modulo;
                }
            }
        }

        for (size_t size = 0; size < all.size(); size++) {
            for (size_t used = 0; used < all[size].size(); used++) {
                int64_t bad = 0;

                for (size_t inner = 0; inner < size; inner++) {
                    bad += extended(size, used, inner);
                }

                strong[size][used] = (all[size][used] - bad % modulo + modulo) % modulo;
            }
        }
    }

    int64_t extended(size_t size, size_t used, size_t inner) const {
        int64_t sum = 0;

        for (size_t part = 0; part < used; part++) {
            int64_t first = strong[inner][part] * choose[used][part] % modulo;
            int64_t second = twos[part * (size - inner)] * different[size - inner][used - part] % modulo;
            sum = (sum + first * second) % modulo;
        }

        return sum * choose[size][inner] % modulo;
    }
};

int main() {
    int64_t length, bits, modulo;
    cin >> length >> bits >> modulo;
    Counting counting(length, bits, modulo);
    counting.fillAll();
    int64_t total = 0;

    for (int64_t used = 0; used <= bits; used++) {
        int64_t single = length % 2 == 1 ? counting.extended(length, used, length - 1) : 0;
        total = (total + (counting.strong[length][used] + single) % modulo * counting.choose[bits][used]) %
                modulo;
    }

    cout << total << '\n';
}
