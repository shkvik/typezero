#include <algorithm>
#include <cstdint>

class Solution {
public:
    int64_t maxTeams(int64_t experienced, int64_t newbies) {
        int64_t byThree = (experienced + newbies) / 3;

        return std::min(std::min(experienced, newbies), byThree);
    }
};
