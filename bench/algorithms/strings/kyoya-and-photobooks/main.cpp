#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string book;
    cin >> book;
    cout << 26 * (book.size() + 1) - book.size() << '\n';
}
