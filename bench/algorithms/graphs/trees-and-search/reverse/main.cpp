#include "../../../shared/shared.hpp"

using namespace std;

string binary(int64_t value) {
    string text;

    for (int64_t rest = value; rest > 0; rest /= 2) {
        text += static_cast<char>('0' + rest % 2);
    }

    return {text.rbegin(), text.rend()};
}

string turned(const string& text) {
    return {text.rbegin(), text.rend()};
}

// Tells if the goal is the core with only ones on both sides.
bool isReached(const string& goal, const string& core) {
    for (size_t place = 0; place + core.size() <= goal.size(); place++) {
        string rest = goal.substr(0, place) + goal.substr(place + core.size());

        if (goal.compare(place, core.size(), core) == 0 && !rest.contains('0')) {
            return true;
        }
    }

    return false;
}

int main() {
    int64_t from, to;
    cin >> from >> to;
    string start = binary(from);
    string goal = binary(to);
    string stripped = start.substr(0, start.rfind('1') + 1);
    bool isPossible = from == to;

    for (const string& core : {stripped, turned(stripped), start + "1", turned(start + "1")}) {
        isPossible = isPossible || isReached(goal, core);
    }

    cout << (isPossible ? "YES" : "NO") << '\n';
}
