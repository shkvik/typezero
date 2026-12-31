#include "../../shared/shared.hpp"

using namespace std;

struct Vector {
    int64_t x;
    int64_t y;

    Vector turned() const {
        return {y, -x};
    }

    int64_t dot(Vector other) const {
        return x * other.x + y * other.y;
    }

    // If a vector is a sum of steps that can be turned.
    bool isMadeOf(Vector step) const {
        int64_t size = step.dot(step);

        if (size == 0) {
            return x == 0 && y == 0;
        }

        return dot(step) % size == 0 && dot(step.turned()) % size == 0;
    }
};

int main() {
    Vector from, to, step;
    cin >> from.x >> from.y >> to.x >> to.y >> step.x >> step.y;
    bool isFound = false;

    for (int turn = 0; turn < 4; turn++) {
        isFound = isFound || Vector{to.x - from.x, to.y - from.y}.isMadeOf(step);
        from = from.turned();
    }

    cout << (isFound ? "YES" : "NO") << '\n';
}
