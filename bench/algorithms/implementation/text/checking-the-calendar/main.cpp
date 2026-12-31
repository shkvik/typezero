#include "../../../shared/shared.hpp"

using namespace std;

const vector<string> days = {"monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday"};

int64_t readDay() {
    string name;
    cin >> name;

    return ranges::find(days, name) - days.begin();
}

int main() {
    int64_t from = readDay();
    int64_t gap = (readDay() - from + 7) % 7;
    cout << (gap == 0 || gap == 2 || gap == 3 ? "YES" : "NO") << '\n';
}
