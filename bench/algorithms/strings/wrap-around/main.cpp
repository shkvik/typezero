#include "../../shared/shared.hpp"

using namespace std;

size_t nextState(const string& text, size_t state, char digit) {
    string seen = text.substr(0, state) + digit;
    size_t size = min(seen.size(), text.size());

    while (!seen.ends_with(text.substr(0, size))) {
        size--;
    }

    return size;
}

int main() {
    int64_t length;
    string text;
    cin >> length >> text;
    vector<array<size_t, 2>> steps;

    for (size_t state = 0; state < text.size(); state++) {
        steps.push_back({nextState(text, state, '0'), nextState(text, state, '1')});
    }

    int64_t without = 0;

    for (size_t start = 0; start < text.size(); start++) {
        vector<int64_t> ways(text.size() + 1);
        ways[start] = 1;

        for (int64_t place = 0; place < length; place++) {
            vector<int64_t> following(text.size() + 1);

            for (size_t state = 0; state < text.size(); state++) {
                following[steps[state][0]] += ways[state];
                following[steps[state][1]] += ways[state];
            }

            ways = following;
        }

        without += ways[start];
    }

    cout << (1LL << length) - without << '\n';
}
