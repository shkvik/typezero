#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> numbers = readInts(size);
    bool isPossible = size % 2 == 1 && numbers.front() % 2 == 1 && numbers.back() % 2 == 1;
    cout << (isPossible ? "Yes" : "No") << '\n';
}
