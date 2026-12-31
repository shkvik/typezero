#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t friends, items, threshold;
    cin >> friends >> items >> threshold;
    vector<int64_t> likes(items);

    for (const string& answers : readList<string>(friends)) {
        for (int64_t index = 0; index < items; index++) {
            likes[index] += answers[index] == 'Y' ? 1 : 0;
        }
    }

    cout << ranges::count_if(likes, [&](int64_t count) { return count >= threshold; }) << '\n';
}
