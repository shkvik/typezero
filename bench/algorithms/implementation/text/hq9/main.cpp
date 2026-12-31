#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    cout << (readText().find_first_of("HQ9") != string::npos ? "YES" : "NO") << '\n';
}
