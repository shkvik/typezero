#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t startA, endA, periodA, startB, endB, periodB;
    cin >> startA >> endA >> periodA >> startB >> endB >> periodB;
    int64_t step = gcd(periodA, periodB);
    int64_t lengthA = endA - startA + 1;
    int64_t lengthB = endB - startB + 1;
    int64_t shift = ((startB - startA) % step + step) % step;
    int64_t later = min(lengthA - shift, lengthB);
    int64_t earlier = min(lengthB - step + shift, lengthA);
    cout << max({0L * step, later, earlier}) << '\n';
}
