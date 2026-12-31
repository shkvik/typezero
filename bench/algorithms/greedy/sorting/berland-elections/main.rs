use shared::read_ints;

struct Race {
    votes: Vec<i64>,
    times: Vec<usize>,
    seats: usize,
    left: i64,
}

impl Race {
    /// 1 for a sure seat, 2 for a possible one, 3 for none.
    fn outcome(&self, own: usize) -> i64 {
        let (votes, times) = (&self.votes, &self.times);
        let most = votes[own] + self.left;
        let others = || (0..votes.len()).filter(|other| *other != own);
        let is_above = |other: &usize| {
            votes[*other] > most || (votes[*other] == most && (self.left > 0 || times[*other] < times[own]))
        };

        if most == 0 || others().filter(is_above).count() >= self.seats {
            return 3;
        }
        if votes[own] == 0 {
            return 2;
        }

        let need = |other: usize| {
            let gap = votes[own] - votes[other];

            if gap < 0 || (gap == 0 && times[other] < times[own]) {
                0
            } else {
                gap + 1
            }
        };

        let mut needs: Vec<i64> = others().map(need).collect();
        needs.sort();
        let mut rest = self.left;
        let above = needs.iter().take_while(|need| {
            rest -= **need;
            rest >= 0
        });

        if above.count() >= self.seats {
            2
        } else {
            1
        }
    }
}

fn main() {
    let numbers = read_ints();
    let (count, seats, citizens, voted) = (numbers[0] as usize, numbers[1] as usize, numbers[2], numbers[3]);
    let mut race = Race { votes: vec![0; count], times: vec![0; count], seats, left: citizens - voted };

    for (time, candidate) in read_ints().iter().enumerate() {
        race.votes[*candidate as usize - 1] += 1;
        race.times[*candidate as usize - 1] = time;
    }

    for own in 0..count {
        print!("{} ", race.outcome(own));
    }

    println!();
}
