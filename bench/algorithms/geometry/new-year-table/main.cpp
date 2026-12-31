#include "../../shared/shared.hpp"

using namespace std;

bool isEnough(int64_t plates, int64_t table, int64_t plate) {
    if (plates <= 2) {
        return plates * plate <= table;
    }

    double half = double(table - plate) * sin(acos(-1.0) / double(plates));

    return plate <= table && half + 1e-8 >= double(plate);
}

int main() {
    int64_t plates, table, plate;
    cin >> plates >> table >> plate;
    cout << (isEnough(plates, table, plate) ? "YES" : "NO") << '\n';
}
