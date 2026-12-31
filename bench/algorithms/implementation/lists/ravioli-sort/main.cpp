#include "../../../shared/shared.hpp"

using namespace std;

bool isStable(vector<int64_t> stacks) {
    while (!stacks.empty()) {
        for (size_t place = 1; place < stacks.size(); place++) {
            if (abs(stacks[place] - stacks[place - 1]) >= 2) {
                return false;
            }
        }

        stacks.erase(max_element(stacks.begin(), stacks.end()));
    }

    return true;
}

int main() {
    int64_t size;
    cin >> size;
    cout << (isStable(readInts(size)) ? "YES" : "NO") << '\n';
}
