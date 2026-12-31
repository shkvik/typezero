#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    string row;
    cin >> size >> row;
    vector<int64_t> groups;

    for (int64_t index = 0; index < size; index++) {
        if (row[index] == 'W') {
            continue;
        }
        if (index == 0 || row[index - 1] == 'W') {
            groups.push_back(0);
        }

        groups.back()++;
    }

    cout << groups.size() << '\n';

    for (int64_t group : groups) {
        cout << group << ' ';
    }
}
