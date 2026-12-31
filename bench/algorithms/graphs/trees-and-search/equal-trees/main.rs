use shared::{read_int, read_ints};

/// The set of the vertices above each one.
fn ancestors(parents: &[i64]) -> Vec<u64> {
    (0..=parents.len())
        .map(|vertex| {
            let mut mask = 0;
            let mut place = vertex;

            while place != 0 {
                place = parents[place - 1] as usize - 1;
                mask |= 1 << place;
            }

            mask
        })
        .collect()
}

/// The vertices that can not stay together with each one.
struct Conflicts {
    masks: Vec<u64>,
}

impl Conflicts {
    fn new(first: &[u64], second: &[u64]) -> Conflicts {
        let mut masks = vec![0; first.len()];

        for vertex in 0..masks.len() {
            for other in 0..masks.len() {
                if (first[vertex] ^ second[vertex]) >> other & 1 == 1 {
                    masks[other] |= 1 << vertex;
                    masks[vertex] |= 1 << other;
                }
            }
        }

        Conflicts { masks }
    }

    /// The most vertices without a conflict among the allowed ones.
    fn largest(&self, allowed: u64) -> u32 {
        if allowed == 0 {
            return 0;
        }

        let (mut worst, mut worst_degree) = (0, 0);

        for (vertex, mask) in self.masks.iter().enumerate().filter(|(vertex, _)| allowed >> vertex & 1 == 1) {
            let degree = (mask & allowed).count_ones();

            if degree <= 1 {
                return 1 + self.largest(allowed & !(mask | 1 << vertex));
            }
            if degree > worst_degree {
                (worst, worst_degree) = (vertex, degree);
            }
        }

        let without = allowed & !(1 << worst);
        self.largest(without).max(1 + self.largest(without & !self.masks[worst]))
    }
}

fn main() {
    let count = read_int();
    let (first, second) = (ancestors(&read_ints()), ancestors(&read_ints()));
    let left = Conflicts::new(&first, &second).largest((1 << count) - 1);
    println!("{}", 2 * (count - left as i64));
}
