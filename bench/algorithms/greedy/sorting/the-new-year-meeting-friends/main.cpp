#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    auto [first, last] = ranges::minmax(readInts(3));
    cout << last - first << '\n';
}
