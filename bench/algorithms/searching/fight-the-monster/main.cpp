#include "../../shared/shared.hpp"

using namespace std;

struct Fighter {
    int64_t health;
    int64_t attack;
    int64_t defence;
};

Fighter readFighter() {
    Fighter fighter;
    cin >> fighter.health >> fighter.attack >> fighter.defence;

    return fighter;
}

int main() {
    Fighter yang = readFighter();
    Fighter monster = readFighter();
    Fighter price = readFighter();
    int64_t best = INT64_MAX;

    for (int64_t attack = yang.attack; attack <= 200; attack++) {
        int64_t hit = attack - monster.defence;

        if (hit <= 0) {
            continue;
        }

        int64_t seconds = (monster.health + hit - 1) / hit;

        for (int64_t defence = yang.defence; defence <= 100; defence++) {
            int64_t lost = max<int64_t>(0, monster.attack - defence) * seconds;
            int64_t health = max<int64_t>(0, lost + 1 - yang.health);
            int64_t skills = (attack - yang.attack) * price.attack + (defence - yang.defence) * price.defence;
            best = min(best, health * price.health + skills);
        }
    }

    cout << best << '\n';
}
