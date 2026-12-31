#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t tables;
    cin >> tables;
    int64_t bugs = tables * (tables + 1) / 2 * (tables + 2) / 3 * (tables + 3) * (tables + 4) / 20;
    int64_t features = tables * (tables + 1) * (tables + 2) / 6;
    cout << bugs * features << '\n';
}
