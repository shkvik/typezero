#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t sasha, masha, price;
    cin >> sasha >> masha >> price;
    int64_t first = sasha % price;
    int64_t second = masha % price;
    int64_t gift = first + second >= price ? price - max(first, second) : 0;
    cout << (sasha + masha) / price << ' ' << gift << '\n';
}
