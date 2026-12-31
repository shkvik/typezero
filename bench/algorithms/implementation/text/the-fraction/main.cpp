#include "../../../shared/shared.hpp"

using namespace std;

int64_t tenPower(size_t exponent) {
    return stoll("1" + string(exponent, '0'));
}

int main() {
    string text;
    cin >> text;
    size_t bracket = text.find('(');
    string start = text.substr(2, bracket - 2);
    string period = text.substr(bracket + 1, text.size() - bracket - 2);
    int64_t head = start.empty() ? 0 : stoll(start);
    int64_t nines = tenPower(period.size()) - 1;
    int64_t over = head * nines + stoll(period);
    int64_t under = nines * tenPower(start.size());
    int64_t divisor = gcd(over, under);
    cout << over / divisor << '/' << under / divisor << '\n';
}
