#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> list = readInts(size);
    set<int64_t> scores(list.begin(), list.end());
    scores.erase(0);
    cout << scores.size() << '\n';
}
