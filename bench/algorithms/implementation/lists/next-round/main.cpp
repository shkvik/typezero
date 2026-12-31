#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, place;
    cin >> size >> place;
    vector<int64_t> scores = readInts(size);
    int64_t least = max<int64_t>(1, scores[place - 1]);
    cout << ranges::count_if(scores, [&](int64_t score) { return score >= least; }) << '\n';
}
