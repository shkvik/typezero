#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    cout << (size % 2 == 0 ? "white\n1 2\n" : "black\n");
}
