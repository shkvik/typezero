#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t exams, sum;
    cin >> exams >> sum;
    cout << max<int64_t>(0, 3 * exams - sum) << '\n';
}
