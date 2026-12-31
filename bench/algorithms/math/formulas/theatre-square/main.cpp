#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t width, height, stone;
    cin >> width >> height >> stone;
    auto stonesFor = [&](int64_t side) {
        return (side + stone - 1) / stone;
    };

    cout << stonesFor(width) * stonesFor(height) << '\n';
}
