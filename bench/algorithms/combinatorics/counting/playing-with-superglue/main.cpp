#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t rows, columns, x1, y1, x2, y2;
    cin >> rows >> columns >> x1 >> y1 >> x2 >> y2;
    int64_t across = abs(x1 - x2);
    int64_t down = abs(y1 - y2);
    cout << (across > 4 || down > 4 || across + down >= 7 ? "Second" : "First") << '\n';
}
