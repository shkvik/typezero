#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t vertices;
    cin >> vertices;
    int64_t last = vertices - 1;
    int64_t weight = 0;
    // Each vertex is linked by an edge as heavy as its lowest bit.
    for (int64_t bit = 1; bit <= last; bit *= 2) {
        weight += (last / bit - last / (2 * bit)) * bit;
    }

    cout << weight << '\n';
}
