#include "../../../shared/shared.hpp"

using namespace std;

const vector<string> presidents = {
    "Washington", "Adams",      "Jefferson", "Madison",  "Monroe",   "Adams",     "Jackson",  "Van Buren",
    "Harrison",   "Tyler",      "Polk",      "Taylor",   "Fillmore", "Pierce",    "Buchanan", "Lincoln",
    "Johnson",    "Grant",      "Hayes",     "Garfield", "Arthur",   "Cleveland", "Harrison", "Cleveland",
    "McKinley",   "Roosevelt",  "Taft",      "Wilson",   "Harding",  "Coolidge",  "Hoover",   "Roosevelt",
    "Truman",     "Eisenhower", "Kennedy",   "Johnson",  "Nixon",    "Ford",      "Carter",   "Reagan"};

int main() {
    int64_t number;
    cin >> number;
    cout << presidents[number - 1] << '\n';
}
