#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string cards;
    cin >> cards;
    cout << ranges::count_if(cards, [](char side) { return string("aeiou13579").contains(side); }) << '\n';
}
