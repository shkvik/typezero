#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t weight, top;
    cin >> weight >> top;
    unordered_map<int64_t, int64_t> stones;

    for (int index = 0; index < 2; index++) {
        int64_t stone, place;
        cin >> stone >> place;
        stones[place] = stone;
    }

    for (int64_t height = top; height > 0; height--) {
        weight = max<int64_t>(0, weight + height - stones[height]);
    }

    cout << weight << '\n';
}
