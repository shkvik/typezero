#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t sections;
    cin >> sections;
    int64_t odd = sections % 2;
    cout << string(odd, '7') << string(sections / 2 - odd, '1') << '\n';
}
