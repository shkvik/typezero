#include "../../../shared/shared.hpp"

using namespace std;

void build(int64_t value, int64_t digits, vector<int64_t>& lucky) {
    if (digits > 0) {
        lucky.push_back(value);
    }
    if (digits < 10) {
        build(value * 10 + 4, digits + 1, lucky);
        build(value * 10 + 7, digits + 1, lucky);
    }
}

int main() {
    int64_t from, to;
    cin >> from >> to;
    vector<int64_t> lucky;
    build(0, 0, lucky);
    sort(lucky.begin(), lucky.end());
    int64_t answer = 0;
    int64_t place = from;

    for (int64_t number : lucky) {
        int64_t last = min(number, to);

        if (last >= place) {
            answer += number * (last - place + 1);
            place = last + 1;
        }
    }

    cout << answer << '\n';
}
