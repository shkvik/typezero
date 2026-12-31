#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t students, ratio;
    cin >> students >> ratio;
    int64_t diplomas = students / 2 / (ratio + 1);
    int64_t certificates = diplomas * ratio;
    cout << diplomas << ' ' << certificates << ' ' << students - diplomas - certificates << '\n';
}
