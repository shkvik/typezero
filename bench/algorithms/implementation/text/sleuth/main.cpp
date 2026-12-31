#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string question = readText();
    char last = question[question.find_last_not_of(" ?")];
    cout << (string("AEIOUYaeiouy").contains(last) ? "YES" : "NO") << '\n';
}
