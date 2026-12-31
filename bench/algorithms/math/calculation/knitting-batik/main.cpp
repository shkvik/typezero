#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t rows, columns, colors, height, width, ax, ay, bx, by;
    cin >> rows >> columns >> colors >> height >> width >> ax >> ay >> bx >> by;
    int64_t covered = ax == bx && ay == by ? 0 : height * width;
    cout << power(colors, rows * columns - covered, 1'000'000'007) << '\n';
}
