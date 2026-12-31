#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string name;
    cin >> name;
    int64_t found = 0;

    for (string person : {"Danil", "Olya", "Slava", "Ann", "Nikita"}) {
        for (size_t place = name.find(person); place != string::npos; place = name.find(person, place + 1)) {
            found++;
        }
    }

    cout << (found == 1 ? "YES" : "NO") << '\n';
}
