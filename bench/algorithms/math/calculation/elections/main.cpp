#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t students;
    cin >> students;
    vector<int64_t> votes = readInts(students);
    int64_t total = accumulate(votes.begin(), votes.end(), 0LL);
    cout << max(ranges::max(votes), 2 * total / students + 1) << '\n';
}
