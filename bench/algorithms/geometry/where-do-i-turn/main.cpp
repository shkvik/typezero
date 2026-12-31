#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t startX, startY, turnX, turnY, endX, endY;
    cin >> startX >> startY >> turnX >> turnY >> endX >> endY;
    int64_t crossed = (turnX - startX) * (endY - turnY) - (turnY - startY) * (endX - turnX);
    cout << (crossed == 0 ? "TOWARDS" : crossed > 0 ? "LEFT" : "RIGHT") << '\n';
}
