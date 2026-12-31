#include "../../shared/shared.hpp"

using namespace std;

void arrange(const string& text, const string& rest, unordered_set<string>& orders) {
    if (rest.empty()) {
        orders.insert(text);
    }

    for (size_t index = 0; index < rest.size(); index++) {
        if (rest.find(rest[index]) == index) {
            arrange(text + rest[index], rest.substr(0, index) + rest.substr(index + 1), orders);
        }
    }
}

int main() {
    string gems;
    cin >> gems;
    unordered_set<string> orders;
    arrange("", gems, orders);
    vector<vector<int>> turns = {{2, 3, 1, 0, 4, 5}, {0, 1, 4, 5, 3, 2}};
    unordered_set<string> visited;
    int64_t ways = 0;

    for (const string& order : orders) {
        if (!visited.insert(order).second) {
            continue;
        }

        ways++;
        vector<string> list = {order};

        for (size_t head = 0; head < list.size(); head++) {
            for (const vector<int>& turn : turns) {
                string turned;

                for (int place : turn) {
                    turned += list[head][place];
                }
                if (visited.insert(turned).second) {
                    list.push_back(turned);
                }
            }
        }
    }

    cout << ways << '\n';
}
