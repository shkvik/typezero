#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t length;
    cin >> length;
    unordered_set<int64_t> members;
    int64_t now = 1;
    int64_t next = 1;

    while (now <= length) {
        members.insert(now);
        now = exchange(next, now + next);
    }

    string name;

    for (int64_t place = 1; place <= length; place++) {
        name += members.contains(place) ? 'O' : 'o';
    }

    cout << name << '\n';
}
