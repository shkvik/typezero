#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    string days;
    cin >> size >> days;
    cout << (days.front() == 'S' && days.back() == 'F' ? "YES" : "NO") << '\n';
}
