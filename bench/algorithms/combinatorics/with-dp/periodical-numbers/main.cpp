#include "../../../shared/shared.hpp"

using namespace std;

int64_t lengthOf(int64_t value) {
    return bit_width(uint64_t(value));
}

// The numbers of a length that are not above the limit and repeat a shorter part.
int64_t ofLength(int64_t length, int64_t limit) {
    vector<int64_t> exact(length);

    for (int64_t size = 1; size < length; size++) {
        if (length % size != 0) {
            continue;
        }

        int64_t numbers = int64_t(1) << (size - 1);

        if (length == lengthOf(limit)) {
            int64_t start = limit >> (length - size);
            int64_t whole = 0;

            for (int64_t place = 0; place < length; place += size) {
                whole = whole << size | start;
            }

            numbers = start - numbers + (whole <= limit ? 1 : 0);
        }

        for (int64_t part = 1; part < size; part++) {
            numbers -= size % part == 0 ? exact[part] : 0;
        }

        exact[size] = numbers;
    }

    return sumOf(exact);
}

int64_t upTo(int64_t limit) {
    int64_t total = 0;

    for (int64_t length = 1; length <= lengthOf(limit); length++) {
        total += ofLength(length, limit);
    }

    return total;
}

int main() {
    int64_t low, high;
    cin >> low >> high;
    cout << upTo(high) - upTo(low - 1) << '\n';
}
