#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, mex;
    cin >> size >> mex;
    vector<int64_t> list = readInts(size);
    set<int64_t> numbers(list.begin(), list.end());
    int64_t operations = numbers.contains(mex) ? 1 : 0;

    for (int64_t number = 0; number < mex; number++) {
        operations += numbers.contains(number) ? 0 : 1;
    }

    cout << operations << '\n';
}
