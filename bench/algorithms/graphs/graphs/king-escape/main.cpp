#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int size, queenX, queenY, fromX, fromY, toX, toY;
    cin >> size >> queenX >> queenY >> fromX >> fromY >> toX >> toY;
    bool isSafe = (fromX < queenX) == (toX < queenX) && (fromY < queenY) == (toY < queenY);
    cout << (isSafe ? "YES" : "NO") << '\n';
}
