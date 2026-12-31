#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t a, b, c, d, e, f;
    cin >> a >> b >> c >> d >> e >> f;
    bool hasLead = b > 0 && (a == 0 || b * d * f > a * c * e);
    cout << (d > 0 && (c == 0 || hasLead) ? "Ron" : "Hermione") << '\n';
}
