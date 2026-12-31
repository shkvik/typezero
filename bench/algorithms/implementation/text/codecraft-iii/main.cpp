#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    const vector<string> months = {"January", "February", "March",     "April",   "May",      "June",
                                   "July",    "August",   "September", "October", "November", "December"};
    string name;
    int64_t passed;
    cin >> name >> passed;
    cout << months[(ranges::find(months, name) - months.begin() + passed) % 12] << '\n';
}
