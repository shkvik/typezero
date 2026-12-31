#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    string signs;
    cin >> size >> signs;
    int64_t stones = 0;

    for (char sign : signs) {
        stones = sign == '+' ? stones + 1 : max<int64_t>(0, stones - 1);
    }

    cout << stones << '\n';
}
