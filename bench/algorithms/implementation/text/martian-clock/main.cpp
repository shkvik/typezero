#include "../../../shared/shared.hpp"

using namespace std;

vector<int64_t> toDigits(const string& part) {
    vector<int64_t> digits;

    for (char digit : part) {
        digits.push_back(isdigit(digit) ? digit - '0' : digit - 'A' + 10);
    }

    return digits;
}

int64_t valueIn(const vector<int64_t>& digits, int64_t radix) {
    int64_t value = 0;

    for (int64_t digit : digits) {
        value = value * radix + digit;
    }

    return value;
}

int main() {
    string time;
    cin >> time;
    size_t colon = time.find(':');
    vector<int64_t> hours = toDigits(time.substr(0, colon));
    vector<int64_t> minutes = toDigits(time.substr(colon + 1));
    auto isTime = [&](int64_t radix) {
        return valueIn(hours, radix) < 24 && valueIn(minutes, radix) < 60;
    };

    if (isTime(100)) {
        cout << "-1\n";

        return 0;
    }

    int64_t smallest = max({int64_t(1), ranges::max(hours), ranges::max(minutes)}) + 1;

    if (!isTime(smallest)) {
        cout << 0;
    }

    for (int64_t radix = smallest; isTime(radix); radix++) {
        cout << radix << ' ';
    }
}
