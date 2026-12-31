use shared::{read_ints, read_pair};

const FAR: i64 = 1_000_000_000_000;

struct Chest<'a> {
    steps: &'a [usize],
    prices: &'a [i64],
    locks: Vec<i64>,
    goals: Vec<i64>,
}

impl Chest<'_> {
    /// Gives out the coins that are left among the keys from this one on.
    fn spread(&mut self, state: usize, key: usize, left: i64, paid: i64) {
        if left == 0 {
            self.goals[state] = self.goals[state].min(paid);

            return;
        }
        if key == self.prices.len() {
            return;
        }

        let step = self.steps[key];
        let room = self.prices[key] - (state / step % 5) as i64;

        for own in 0..=room.min(left) {
            let cost = if own > 0 { self.locks[key] } else { 0 };
            self.spread(state + own as usize * step, key + 1, left - own, paid + cost);
        }
    }
}

fn main() {
    let (_, keys) = read_pair();
    let coins = read_ints();
    let prices = read_ints();
    let steps: Vec<usize> = (0..=keys as u32).map(|key| 5usize.pow(key)).collect();
    let mut costs = vec![FAR; steps[keys as usize]];
    costs[0] = 0;

    for own in coins {
        let goals = vec![FAR; costs.len()];
        let mut chest = Chest { steps: &steps, prices: &prices, locks: read_ints(), goals };

        for (state, paid) in costs.iter().enumerate().filter(|(_, paid)| **paid < FAR) {
            chest.spread(state, 0, own, *paid);
        }

        costs = chest.goals;
    }

    let best = costs.into_iter().min().unwrap_or(FAR);
    println!("{}", if best == FAR { -1 } else { best });
}
