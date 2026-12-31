#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t all, friends, known, wanted;
    cin >> all >> friends >> known >> wanted;
    int64_t each = (known + wanted + friends - 1) / friends;
    cout << (each > all / friends ? -1 : each) << '\n';
}
