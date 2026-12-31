#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t smallest = ranges::min(readInts(4));
    int64_t from, to;
    cin >> from >> to;
    cout << max<int64_t>(0, min(to, smallest - 1) - from + 1) << '\n';
}
