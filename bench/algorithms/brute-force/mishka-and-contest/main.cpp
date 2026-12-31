#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, skill;
    cin >> size >> skill;
    vector<int64_t> problems = readInts(size);
    auto isHard = [&](int64_t own) {
        return own > skill;
    };

    auto first = find_if(problems.begin(), problems.end(), isHard);
    auto last = find_if(problems.rbegin(), problems.rend(), isHard).base();
    cout << size - max<int64_t>(0, last - first) << '\n';
}
