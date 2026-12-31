#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> grades = readInts(size);
    sort(grades.begin(), grades.end());
    int64_t sum = sumOf(grades);
    int64_t works = 0;

    while (2 * sum < 9 * size) {
        sum += 5 - grades[works];
        works++;
    }

    cout << works << '\n';
}
