#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int height, width;
    string rows, columns;
    cin >> height >> width >> rows >> columns;
    string border = {rows.front(), columns.back(), rows.back(), columns.front()};
    cout << (border == ">v<^" || border == "<^>v" ? "YES" : "NO") << '\n';
}
