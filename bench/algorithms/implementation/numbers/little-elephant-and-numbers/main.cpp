#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string text;
    cin >> text;
    int64_t value = stoll(text);
    auto hasCommon = [&](int64_t divisor) {
        return to_string(divisor).find_first_of(text) != string::npos;
    };

    int64_t good = 0;

    for (int64_t divisor = 1; divisor * divisor <= value; divisor++) {
        if (value % divisor != 0) {
            continue;
        }

        good += hasCommon(divisor) ? 1 : 0;
        good += divisor != value / divisor && hasCommon(value / divisor) ? 1 : 0;
    }

    cout << good << '\n';
}
