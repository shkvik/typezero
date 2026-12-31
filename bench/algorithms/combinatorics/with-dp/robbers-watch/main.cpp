#include "../../../shared/shared.hpp"

using namespace std;

int64_t placesFor(int64_t most) {
    return most < 7 ? 1 : 1 + placesFor(most / 7);
}

struct Watch {
    int64_t hours;
    int64_t minutes;
    int64_t hourPlaces = placesFor(hours - 1);
    int64_t minutePlaces = placesFor(minutes - 1);

    int64_t momentsFrom(int64_t place, int used, int64_t hour, int64_t minute) const {
        if (place == hourPlaces + minutePlaces) {
            return hour < hours && minute < minutes ? 1 : 0;
        }

        int64_t total = 0;

        for (int digit = 0; digit < 7; digit++) {
            if ((used >> digit & 1) == 1) {
                continue;
            }

            bool isHour = place < hourPlaces;
            int64_t laterHour = isHour ? hour * 7 + digit : hour;
            int64_t laterMinute = isHour ? minute : minute * 7 + digit;
            total += momentsFrom(place + 1, used | 1 << digit, laterHour, laterMinute);
        }

        return total;
    }
};

int main() {
    Watch watch;
    int64_t hours, minutes;
    cin >> hours >> minutes;
    watch = Watch{hours, minutes};
    cout << (watch.hourPlaces + watch.minutePlaces > 7 ? 0 : watch.momentsFrom(0, 0, 0, 0)) << '\n';
}
