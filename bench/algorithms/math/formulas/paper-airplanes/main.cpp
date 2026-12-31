#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t people, planes, sheet, pack;
    cin >> people >> planes >> sheet >> pack;
    int64_t sheets = (planes + sheet - 1) / sheet * people;
    cout << (sheets + pack - 1) / pack << '\n';
}
