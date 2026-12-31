use shared::{power, read_triple};

struct Contest {
    seats: usize,
    people: usize,
    modulo: i64,
    choices: Vec<Vec<i64>>,
    /// The ways to fill a block of seats and the sums of the steps over them.
    ways: Vec<i64>,
    sums: Vec<i64>,
}

impl Contest {
    fn new(seats: usize, people: usize, modulo: i64) -> Contest {
        let mut choices = vec![vec![0; people + 1]; people + 1];

        for all in 0..=people {
            choices[all][0] = 1;

            for taken in 1..=all {
                choices[all][taken] = (choices[all - 1][taken - 1] + choices[all - 1][taken]) % modulo;
            }
        }

        Contest { seats, people, modulo, choices, ways: vec![1], sums: vec![0] }
    }

    fn fill_blocks(&mut self) {
        let modulo = self.modulo;

        for size in 1..=self.people {
            let mut sum = 0;

            for left in 0..size {
                let right = size - 1 - left;
                let both = self.ways[left] * self.ways[right] % modulo;
                let old = (self.sums[left] * self.ways[right] + self.ways[left] * self.sums[right]) % modulo;
                let walked = (left * (left + 1) + right * (right + 1)) / 2;
                let here = (old * (size as i64 + 1) + both * walked as i64) % modulo;
                sum = (sum + here * self.choices[size - 1][left]) % modulo;
            }

            let free = power(size as i64 + 1, size as i64 - 1, modulo);
            self.ways.push(free * power(2, size as i64, modulo) % modulo);
            self.sums.push(sum);
        }
    }

    fn join_blocks(&self) -> i64 {
        let modulo = self.modulo;
        let mut ways = vec![0; self.people + 1];
        let mut sums = vec![0; self.people + 1];
        ways[0] = 1;

        for _ in 0..=self.seats - self.people {
            let mut next_ways = Vec::new();
            let mut next_sums = Vec::new();

            for total in 0..=self.people {
                let mut way = 0;
                let mut sum = 0;

                for size in 0..=total {
                    let chosen = self.choices[total][size];
                    let before = ways[total - size] * chosen % modulo;
                    let before_sum = sums[total - size] * chosen % modulo;
                    way = (way + before * self.ways[size]) % modulo;
                    sum = (sum + before_sum * self.ways[size] % modulo + before * self.sums[size] % modulo)
                        % modulo;
                }

                next_ways.push(way);
                next_sums.push(sum);
            }

            ways = next_ways;
            sums = next_sums;
        }

        sums[self.people]
    }
}

fn main() {
    let (seats, people, modulo) = read_triple();
    let mut contest = Contest::new(seats as usize, people as usize, modulo);
    contest.fill_blocks();
    println!("{}", contest.join_blocks());
}
