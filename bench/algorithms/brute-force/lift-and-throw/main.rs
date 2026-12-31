use shared::read_ints;

/// A state in bits: three places of 6 bits, then the marks "moved", "lifted", "thrown" and
/// "holds the one after the next" of the three people.
struct Search {
    moves: Vec<i64>,
    throws: Vec<i64>,
    seen: Vec<u64>,
    stack: Vec<u64>,
    best: i64,
}

fn place_of(state: u64, who: usize) -> i64 {
    (state >> (6 * who) & 63) as i64
}

fn flag(state: u64, bit: usize) -> bool {
    state >> (18 + bit) & 1 == 1
}

fn held_by(state: u64, who: usize) -> Option<usize> {
    if !flag(state, 3 + who) || flag(state, 6 + who) {
        return None;
    }

    Some((who + if flag(state, 9 + who) { 2 } else { 1 }) % 3)
}

impl Search {
    fn visit(&mut self, state: u64) {
        let word = (state >> 6) as usize;
        let bit = 1 << (state & 63);

        if self.seen[word] & bit == 0 {
            self.seen[word] |= bit;
            self.stack.push(state);
        }
    }

    fn placed(&mut self, state: u64, who: usize, place: i64) -> u64 {
        self.best = self.best.max(place);
        state & !(63 << (6 * who)) | (place.min(63) as u64) << (6 * who)
    }

    fn explore(&mut self, state: u64) {
        let held = [held_by(state, 0), held_by(state, 1), held_by(state, 2)];

        for who in 0..3 {
            if held.contains(&Some(who)) {
                continue;
            }

            let place = place_of(state, who);

            match held[who] {
                None => {
                    self.move_to(state, who, place);
                    self.lift(state, who, place, held);
                }

                Some(load) => self.throw(state, who, load, held[load]),
            }
        }
    }

    fn move_to(&mut self, state: u64, who: usize, place: i64) {
        if flag(state, who) {
            return;
        }

        let range = self.moves[who];

        for goal in (place - range).max(1)..=place + range {
            if goal != place_of(state, (who + 1) % 3) && goal != place_of(state, (who + 2) % 3) {
                let next = self.placed(state, who, goal) | 1 << (18 + who);
                self.visit(next);
            }
        }
    }

    fn lift(&mut self, state: u64, who: usize, place: i64, held: [Option<usize>; 3]) {
        if flag(state, 3 + who) {
            return;
        }

        for turn in 1..=2 {
            let other = (who + turn) % 3;

            if (place_of(state, other) - place).abs() != 1 || held.contains(&Some(other)) {
                continue;
            }

            let taken = state | 1 << (21 + who) | (turn as u64 - 1) << (27 + who);
            let mut lifted = self.placed(taken, other, place);

            if let Some(second) = held[other] {
                lifted = self.placed(lifted, second, place);
            }

            self.visit(lifted);
        }
    }

    fn throw(&mut self, state: u64, who: usize, load: usize, second: Option<usize>) {
        let place = place_of(state, who);
        let third = 3 - who - load;
        let range = self.throws[who];

        for goal in (place - range).max(1)..=place + range {
            if goal == place || (second.is_none() && goal == place_of(state, third)) {
                continue;
            }

            let freed = (state | 1 << (24 + who)) & !(1 << (27 + who));
            let mut thrown = self.placed(freed, load, goal);

            if let Some(second) = second {
                thrown = self.placed(thrown, second, goal);
            }

            self.visit(thrown);
        }
    }
}

fn main() {
    let people = [read_ints(), read_ints(), read_ints()];
    let start = people[0][0] | people[1][0] << 6 | people[2][0] << 12;
    let mut search = Search {
        moves: people.iter().map(|person| person[1]).collect(),
        throws: people.iter().map(|person| person[2]).collect(),
        seen: vec![0; 1 << 24],
        stack: vec![start as u64],
        best: people.iter().map(|person| person[0]).max().unwrap(),
    };

    while let Some(state) = search.stack.pop() {
        search.explore(state);
    }

    println!("{}", search.best);
}
