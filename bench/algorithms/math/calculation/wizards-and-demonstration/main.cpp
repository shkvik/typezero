#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t people, wizards, percent;
    cin >> people >> wizards >> percent;
    cout << max<int64_t>(0, (people * percent + 99) / 100 - wizards) << '\n';
}
