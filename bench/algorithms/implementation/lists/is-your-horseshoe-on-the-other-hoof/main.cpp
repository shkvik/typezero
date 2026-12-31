#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    vector<int64_t> shoes = readInts(4);
    cout << 4 - set<int64_t>(shoes.begin(), shoes.end()).size() << '\n';
}
