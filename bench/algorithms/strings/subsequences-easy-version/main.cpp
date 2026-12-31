#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t length, wanted;
    string start;
    cin >> length >> wanted >> start;
    unordered_set<string> seen = {start};
    vector<string> list = {start};
    int64_t cost = 0;

    for (int64_t head = 0; head < ssize(list) && head < wanted; head++) {
        string text = list[head];
        cost += length - ssize(text);

        for (size_t place = 0; place < text.size(); place++) {
            string shorter = text.substr(0, place) + text.substr(place + 1);

            if (seen.insert(shorter).second) {
                list.push_back(shorter);
            }
        }
    }

    cout << (ssize(list) >= wanted ? cost : -1) << '\n';
}
