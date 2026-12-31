#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t a, b, c, d;
    cin >> a >> b >> c >> d;
    vector<int64_t> changes(b + c + 2);

    for (int64_t first = a; first <= b; first++) {
        changes[first + b]++;
        changes[first + c + 1]--;
    }

    int64_t ways = 0;
    int64_t triangles = 0;

    for (int64_t sum = 0; sum < ssize(changes); sum++) {
        ways += changes[sum];
        triangles += ways * max<int64_t>(0, min(d, sum - 1) - c + 1);
    }

    cout << triangles << '\n';
}
