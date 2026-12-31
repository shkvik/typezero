#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t size, base, limit;
    cin >> size >> base >> limit;
    int64_t whole = power(base, size, modulo);
    int64_t ways = 1;
    int64_t share = 1;
    cout << ways;

    for (int64_t rank = 1; rank <= limit; rank++) {
        int64_t unused = (whole - share + modulo) % modulo;
        int64_t larger = share * base % modulo;
        int64_t bases = share * (larger - 1 + modulo) % modulo;

        if (unused == 0 || ways == 0) {
            ways = 0;
        } else {
            ways = ways * (unused * unused % modulo) % modulo * power(bases, modulo - 2, modulo) % modulo;
        }

        cout << ' ' << ways;
        share = larger;
    }

    cout << '\n';
}
