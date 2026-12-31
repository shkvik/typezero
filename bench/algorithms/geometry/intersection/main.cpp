#include "../../shared/shared.hpp"

using namespace std;

struct Line {
    int64_t a;
    int64_t b;
    int64_t c;

    bool isAll() const {
        return a == 0 && b == 0;
    }
};

int64_t common(const Line& one, const Line& other) {
    if ((one.isAll() && one.c != 0) || (other.isAll() && other.c != 0)) {
        return 0;
    }
    if (one.isAll() || other.isAll()) {
        return -1;
    }
    if (one.a * other.b != other.a * one.b) {
        return 1;
    }

    return one.a * other.c == other.a * one.c && one.b * other.c == other.b * one.c ? -1 : 0;
}

int main() {
    Line one, other;
    cin >> one.a >> one.b >> one.c >> other.a >> other.b >> other.c;
    cout << common(one, other) << '\n';
}
