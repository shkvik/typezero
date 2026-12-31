use shared::read_pair;

struct Watch {
    hours: i64,
    minutes: i64,
    hour_places: usize,
    minute_places: usize,
}

fn places(most: i64) -> usize {
    if most < 7 {
        1
    } else {
        1 + places(most / 7)
    }
}

impl Watch {
    fn count(&self, place: usize, used: usize, hour: i64, minute: i64) -> i64 {
        if place == self.hour_places + self.minute_places {
            return (hour < self.hours && minute < self.minutes) as i64;
        }

        let mut total = 0;

        for digit in (0..7).filter(|digit| used >> digit & 1 == 0) {
            let next = used | 1 << digit;
            total += if place < self.hour_places {
                self.count(place + 1, next, hour * 7 + digit, minute)
            } else {
                self.count(place + 1, next, hour, minute * 7 + digit)
            };
        }

        total
    }
}

fn main() {
    let (hours, minutes) = read_pair();
    let watch = Watch { hours, minutes, hour_places: places(hours - 1), minute_places: places(minutes - 1) };
    println!("{}", if watch.hour_places + watch.minute_places > 7 { 0 } else { watch.count(0, 0, 0, 0) });
}
