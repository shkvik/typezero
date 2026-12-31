#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    cout << max<int64_t>(0, ranges::max(readInts(size)) - 25) << '\n';
}
