#include "../../shared/shared.hpp"

using namespace std;

int main() {
    const vector<pair<string, string>> kinds = {
        {"byte", "127"},
        {"short", "32767"},
        {"int", "2147483647"},
        {"long", "9223372036854775807"},
    };

    string number;
    cin >> number;

    for (const auto& [name, most] : kinds) {
        if (number.size() < most.size() || (number.size() == most.size() && number <= most)) {
            cout << name << '\n';

            return 0;
        }
    }

    cout << "BigInteger\n";
}
