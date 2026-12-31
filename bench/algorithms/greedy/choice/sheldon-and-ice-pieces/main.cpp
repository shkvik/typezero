#include "../../../shared/shared.hpp"

using namespace std;

map<char, int64_t> readDigits() {
    string text;
    cin >> text;
    map<char, int64_t> counts;

    for (char symbol : text) {
        counts[symbol == '9' ? '6' : symbol == '5' ? '2' : symbol]++;
    }

    return counts;
}

int main() {
    map<char, int64_t> wanted = readDigits();
    map<char, int64_t> pieces = readDigits();
    int64_t instances = INT64_MAX;

    for (auto [digit, count] : wanted) {
        instances = min(instances, pieces[digit] / count);
    }

    cout << instances << '\n';
}
