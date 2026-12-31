#include "../../../shared/shared.hpp"

using namespace std;

int64_t starts(int64_t size, int64_t jump) {
    int64_t last = size - 1;

    return (last % jump + 1) * (last / jump + 1);
}

int main() {
    int64_t length, width, jump;
    cin >> length >> width >> jump;
    cout << starts(length, jump) * starts(width, jump) << '\n';
}
