#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t width, height, rings;
    cin >> width >> height >> rings;
    int64_t cells = 0;

    for (int64_t ring = 0; ring < rings; ring++) {
        cells += 2 * (width + height - 8 * ring) - 4;
    }

    cout << cells << '\n';
}
