#include "../../shared/shared.hpp"

using namespace std;

bool isDistinct(int64_t number) {
    string digits = to_string(number);

    return set<char>(digits.begin(), digits.end()).size() == digits.size();
}

int main() {
    int64_t from, to;
    cin >> from >> to;

    while (from <= to && !isDistinct(from)) {
        from++;
    }

    cout << (from <= to ? from : -1) << '\n';
}
