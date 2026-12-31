#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    const string turns = "v<^>";
    char start, finish;
    int64_t seconds;
    cin >> start >> finish >> seconds;
    int64_t from = turns.find(start);
    bool isRight = turns[(from + seconds) % 4] == finish;
    bool isLeft = turns[(from + 4 - seconds % 4) % 4] == finish;
    cout << (isRight == isLeft ? "undefined" : isRight ? "cw" : "ccw") << '\n';
}
