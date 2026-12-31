#include <algorithm>
#include <cstdint>
#include <string>
#include <unordered_map>
#include <vector>

class Solution {
public:
    std::vector<int64_t> crossRiver(int64_t limit, const std::vector<int64_t>& weights) {
        struct State {
            int64_t light;
            int64_t heavy;
            bool isHere;
        };

        constexpr int64_t modulo = 1'000'000'007;
        int64_t size = weights.size();
        int64_t allLight = std::count(weights.begin(), weights.end(), 50);
        int64_t allHeavy = size - allLight;
        std::vector<std::vector<int64_t>> choices = {{1}};

        for (int64_t all = 1; all <= size; all++) {
            std::vector<int64_t> row(all + 1, 1);

            for (int64_t taken = 1; taken < all; taken++) {
                row[taken] = (choices[all - 1][taken] + choices[all - 1][taken - 1]) % modulo;
            }

            choices.push_back(std::move(row));
        }

        auto keyOf = [](const State& state) {
            return std::to_string(state.light) + ' ' + std::to_string(state.heavy) + ' ' +
                   (state.isHere ? "true" : "false");
        };

        std::vector<State> queue = {{allLight, allHeavy, true}};
        std::unordered_map<std::string, int64_t> rides = {{keyOf(queue[0]), 0}};
        std::unordered_map<std::string, int64_t> ways = {{keyOf(queue[0]), 1}};

        for (size_t at = 0; at < queue.size(); at++) {
            State state = queue[at];
            std::string key = keyOf(state);
            int64_t ridesHere = rides[key];
            int64_t waysHere = ways[key];
            int64_t light = state.isHere ? state.light : allLight - state.light;
            int64_t heavy = state.isHere ? state.heavy : allHeavy - state.heavy;
            int64_t sign = state.isHere ? -1 : 1;

            for (int64_t first = 0; first <= light; first++) {
                for (int64_t second = 0; second <= heavy; second++) {
                    int64_t weight = first * 50 + second * 100;
                    if (weight == 0 || weight > limit) {
                        continue;
                    }

                    State next = {state.light + sign * first, state.heavy + sign * second, !state.isHere};
                    std::string nextKey = keyOf(next);
                    auto known = rides.find(nextKey);
                    bool isNew = known == rides.end();

                    if (isNew || known->second == ridesHere + 1) {
                        int64_t boats = choices[light][first] * choices[heavy][second] % modulo;
                        int64_t& total = ways[nextKey];

                        total = (total + waysHere * boats) % modulo;
                    }
                    if (isNew) {
                        rides.emplace(std::move(nextKey), ridesHere + 1);
                        queue.push_back(next);
                    }
                }
            }
        }

        std::string last = keyOf({0, 0, false});
        if (!rides.contains(last)) {
            return {-1, 0};
        }

        return {rides[last], ways[last]};
    }
};
