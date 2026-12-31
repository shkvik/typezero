#include "../../shared/shared.hpp"

using namespace std;

struct Part {
    int64_t from;
    int64_t to;

    int64_t ones(int64_t value, int64_t start, int64_t length) const {
        if (value == 0 || start > to || start + length - 1 < from) {
            return 0;
        }
        if (length == 1) {
            return value;
        }

        int64_t half = length / 2;
        int64_t middle = start + half;
        int64_t own = middle >= from && middle <= to ? value % 2 : 0;

        return ones(value / 2, start, half) + own + ones(value / 2, middle + 1, half);
    }
};

int main() {
    int64_t number;
    Part part;
    cin >> number >> part.from >> part.to;
    int64_t whole = 1;

    while (whole <= number) {
        whole *= 2;
    }

    cout << part.ones(number, 1, whole - 1) << '\n';
}
