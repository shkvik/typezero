#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t friends, sheets;
    cin >> friends >> sheets;
    int64_t books = 0;

    for (int64_t count : {2, 5, 8}) {
        books += (count * friends + sheets - 1) / sheets;
    }

    cout << books << '\n';
}
