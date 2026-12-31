#include "../../../shared/shared.hpp"

using namespace std;

string smallest(int64_t length, int64_t left) {
    string text;

    for (int64_t place = 0; place < length; place++) {
        int64_t least = place == 0 && length > 1 ? 1 : 0;
        int64_t digit = max(least, left - 9 * (length - place - 1));
        text += to_string(digit);
        left -= digit;
    }

    return text;
}

string largest(int64_t length, int64_t left) {
    string text;

    for (int64_t place = 0; place < length; place++) {
        int64_t digit = min<int64_t>(9, left);
        text += to_string(digit);
        left -= digit;
    }

    return text;
}

int main() {
    int64_t length, sum;
    cin >> length >> sum;

    if (sum <= 9 * length && (sum > 0 || length == 1)) {
        cout << smallest(length, sum) << ' ' << largest(length, sum) << '\n';
    } else {
        cout << "-1 -1\n";
    }
}
