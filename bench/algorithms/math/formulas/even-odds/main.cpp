#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t count, place;
    cin >> count >> place;
    int64_t odd = (count + 1) / 2;
    cout << (place <= odd ? 2 * place - 1 : 2 * (place - odd)) << '\n';
}
