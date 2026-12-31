#include "../../../shared/shared.hpp"

using namespace std;

bool isLucky(int64_t value) {
    return to_string(value).find_first_not_of("47") == string::npos;
}

// The lucky numbers up to a limit that begin with a value.
int64_t countLucky(int64_t value, int64_t limit) {
    if (value > limit) {
        return 0;
    }

    return (value > 0 ? 1 : 0) + countLucky(value * 10 + 4, limit) + countLucky(value * 10 + 7, limit);
}

int main() {
    int64_t size, order;
    cin >> size >> order;
    int64_t start = size - min<int64_t>(size, 13);
    vector<int64_t> rest;
    int64_t ways = 1;

    for (int64_t number = start + 1; number <= size; number++) {
        rest.push_back(number);
        ways *= int64_t(rest.size());
    }
    if (order > ways) {
        cout << "-1\n";

        return 0;
    }

    int64_t result = countLucky(0, start);
    order--;

    for (int64_t place = start + 1; place <= size; place++) {
        ways /= int64_t(rest.size());
        auto chosen = rest.begin() + order / ways;
        order %= ways;
        result += isLucky(place) && isLucky(*chosen) ? 1 : 0;
        rest.erase(chosen);
    }

    cout << result << '\n';
}
