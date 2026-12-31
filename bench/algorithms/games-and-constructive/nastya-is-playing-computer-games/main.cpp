#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t manholes, start;
    cin >> manholes >> start;
    cout << 3 * manholes + min(start - 1, manholes - start) << '\n';
}
