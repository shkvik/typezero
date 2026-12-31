use shared::read_pair;

struct Metro {
    stations: i64,
    red: i64,
}

impl Metro {
    fn ride(&self, station: i64, length: i64) -> i64 {
        let step = length % self.stations;

        if station < self.red {
            (station + step) % self.stations
        } else {
            (station - step + self.stations) % self.stations
        }
    }

    fn last(&self, start: i64, rides: i64) -> i64 {
        let mut station = start;
        let mut left = rides;

        while left % self.stations != 0 {
            station = self.ride(station, left);
            left -= 1;
        }

        // A block of rides starts at a station with a length that divides by the number of stations.
        let mut seen = vec![-1; self.stations as usize];
        let mut blocks = left / self.stations;

        while blocks > 0 {
            if seen[station as usize] >= 0 {
                blocks %= seen[station as usize] - blocks;
                seen.fill(-1);

                if blocks == 0 {
                    break;
                }
            }

            seen[station as usize] = blocks;

            for length in (1..=self.stations).rev() {
                station = self.ride(station, length);
            }

            blocks -= 1;
        }

        station
    }
}

fn main() {
    let (stations, red) = read_pair();
    let (start, rides) = read_pair();
    println!("{}", Metro { stations, red }.last(start - 1, rides) + 1);
}
