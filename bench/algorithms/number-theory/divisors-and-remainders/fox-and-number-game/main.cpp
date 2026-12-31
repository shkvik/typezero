#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    int64_t common = 0;

    for (int64_t own : readInts(size)) {
        common = gcd(common, own);
    }

    cout << size * common << '\n';
}
