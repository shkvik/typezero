#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> skills = readInts(size);
    sort(skills.begin(), skills.end());
    int64_t problems = 0;

    for (int64_t index = 1; index < size; index += 2) {
        problems += skills[index] - skills[index - 1];
    }

    cout << problems << '\n';
}
