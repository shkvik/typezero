#include "../../shared/shared.hpp"

using namespace std;

int64_t points(const string& part) {
    if (part.size() > 7 || (part.size() > 1 && part[0] == '0')) {
        return -1;
    }

    int64_t value = stoll(part);

    return value <= 1'000'000 ? value : -1;
}

int main() {
    string text;
    cin >> text;
    int64_t most = -1;

    for (size_t first = 1; first < text.size(); first++) {
        for (size_t second = first + 1; second < text.size(); second++) {
            int64_t a = points(text.substr(0, first));
            int64_t b = points(text.substr(first, second - first));
            int64_t c = points(text.substr(second));

            if (min({a, b, c}) >= 0) {
                most = max(most, a + b + c);
            }
        }
    }

    cout << most << '\n';
}
