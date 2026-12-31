#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t height, seconds;
    cin >> height >> seconds;
    int64_t whole = 1LL << height;
    vector<int64_t> level = {seconds * whole};
    int64_t full = 0;

    for (int64_t row = 0; row < height; row++) {
        vector<int64_t> below(level.size() + 1);

        for (size_t index = 0; index < level.size(); index++) {
            if (level[index] >= whole) {
                int64_t rest = (level[index] - whole) / 2;
                full++;
                below[index] += rest;
                below[index + 1] += rest;
            }
        }

        level = below;
    }

    cout << full << '\n';
}
