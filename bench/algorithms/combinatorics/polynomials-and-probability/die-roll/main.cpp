#include "../../../shared/shared.hpp"

using namespace std;

constexpr array<const char*, 6> answers = {"1/1", "5/6", "2/3", "1/2", "1/3", "1/6"};

int main() {
    int64_t first, second;
    cin >> first >> second;
    cout << answers[max(first, second) - 1] << '\n';
}
