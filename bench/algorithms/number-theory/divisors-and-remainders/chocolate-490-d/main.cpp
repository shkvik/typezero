#include "../../../shared/shared.hpp"

using namespace std;

struct Bar {
    int64_t width;
    int64_t height;

    int64_t times(int64_t factor) const {
        int64_t total = 0;

        for (int64_t side : {width, height}) {
            for (; side % factor == 0; side /= factor) {
                total++;
            }
        }

        return total;
    }

    int64_t rest() const {
        int64_t area = width * height;

        for (int64_t factor : {2, 3}) {
            while (area % factor == 0) {
                area /= factor;
            }
        }

        return area;
    }

    void reduce(int64_t factor) {
        int64_t& side = width % factor == 0 ? width : height;
        side = side / factor * (factor - 1);
    }
};

int main() {
    Bar first, second;
    cin >> first.width >> first.height >> second.width >> second.height;

    if (first.rest() != second.rest()) {
        cout << "-1\n";

        return 0;
    }

    int64_t minutes = 0;

    for (int64_t factor : {3, 2}) {
        for (; first.times(factor) > second.times(factor); minutes++) {
            first.reduce(factor);
        }

        for (; second.times(factor) > first.times(factor); minutes++) {
            second.reduce(factor);
        }
    }

    cout << minutes << '\n';
    cout << first.width << ' ' << first.height << '\n';
    cout << second.width << ' ' << second.height << '\n';
}
