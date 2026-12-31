#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t books;
    cin >> books;
    int64_t digits = 0;

    for (int64_t start = 1; start <= books; start *= 10) {
        digits += books - start + 1;
    }

    cout << digits << '\n';
}
