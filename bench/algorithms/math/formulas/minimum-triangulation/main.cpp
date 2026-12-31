#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    int64_t weight = 0;

    for (int64_t vertex = 2; vertex < size; vertex++) {
        weight += vertex * (vertex + 1);
    }

    cout << weight << '\n';
}
