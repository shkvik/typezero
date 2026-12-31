use shared::read_pair;

const MODULO: i64 = 1_000_000_009;

/// The ways by the last bar that can be reached or not and by the distances to the last bars of the other poles.
struct Ways {
    width: usize,
    cells: Vec<i64>,
}

impl Ways {
    fn new(width: usize) -> Ways {
        Ways { width, cells: vec![0; 2 * width * width * width] }
    }

    fn place(&self, is_on: usize, gaps: [usize; 3]) -> usize {
        gaps.iter().fold(is_on, |place, gap| place * self.width + gap)
    }

    fn add(&mut self, is_on: usize, gaps: [usize; 3], count: i64) {
        let place = self.place(is_on, gaps);
        self.cells[place] = (self.cells[place] + count) % MODULO;
    }
}

fn main() {
    let (height, reach) = read_pair();
    let reach = reach as usize;
    let mut ways = Ways::new(reach + 1);
    ways.add(1, [0, 0, 0], 1);

    for _ in 0..height {
        let mut next = Ways::new(reach + 1);

        for is_on in 0..2 {
            for a in 0..=reach {
                for b in a..=reach {
                    for c in b..=reach {
                        let count = ways.cells[ways.place(is_on, [a, b, c])];

                        if count == 0 {
                            continue;
                        }

                        let [near_a, near_b, near_c] = [a, b, c].map(|gap| reach.min(gap + 1));
                        next.add(is_on, [near_a, near_b, near_c], count);
                        for (gap, low, high) in
                            [(a, near_b, near_c), (b, near_a, near_c), (c, near_a, near_b)]
                        {
                            let gaps = if is_on == 1 { [1, low, high] } else { [low, high, reach] };
                            next.add((gap < reach) as usize, gaps, count);
                        }
                    }
                }
            }
        }

        ways = next;
    }

    let lost = ways.cells[ways.place(0, [reach; 3])];
    println!("{}", (ways.cells.iter().sum::<i64>() - lost) % MODULO);
}
