#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t width, height;
    cin >> width >> height;
    cout << power(2, width + height, 998'244'353) << '\n';
}
