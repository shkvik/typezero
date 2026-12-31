use shared::read_triple;

struct Counting {
    modulo: i64,
    choose: Vec<Vec<i64>>,
    twos: Vec<i64>,
    /// The sets of different words, all of the words and those where nothing can be made into a palindrome,
    /// by their number and by the bits that they use.
    distinct: Vec<Vec<i64>>,
    all: Vec<Vec<i64>>,
    strong: Vec<Vec<i64>>,
}

impl Counting {
    fn new(length: usize, bits: usize, modulo: i64) -> Counting {
        let most = length.max(bits) + 1;
        let mut choose = vec![vec![0; most + 1]; most + 1];
        let mut twos = vec![1];

        for index in 0..most * most {
            twos.push(twos[index] * 2 % modulo);
        }

        for row in 0..=most {
            choose[row][0] = 1;

            for taken in 1..=row {
                choose[row][taken] = (choose[row - 1][taken - 1] + choose[row - 1][taken]) % modulo;
            }
        }

        let empty = vec![vec![0; bits + 1]; length + 1];
        Counting { modulo, choose, twos, distinct: empty.clone(), all: empty.clone(), strong: empty }
    }

    fn fill(&mut self) {
        let modulo = self.modulo;

        for size in 0..self.all.len() {
            for used in 0..self.all[size].len() {
                let mut distinct = 0;
                let mut all = 0;

                for part in 0..=used {
                    let ways = self.choose[used][part];
                    let sign = if (used - part) % 2 == 0 { ways } else { modulo - ways };
                    let falling = (1..=size as i64).fold(1, |falling, index| {
                        falling * ((self.twos[part] - index + modulo) % modulo) % modulo
                    });

                    distinct = (distinct + sign * falling) % modulo;
                    all = (all + sign * self.twos[part * size]) % modulo;
                }

                self.distinct[size][used] = distinct;
                self.all[size][used] = all;
            }
        }

        for size in 0..self.all.len() {
            for used in 0..self.all[size].len() {
                let bad: i64 = (0..size).map(|inner| self.extended(size, used, inner)).sum();
                self.strong[size][used] = (self.all[size][used] - bad % modulo + modulo) % modulo;
            }
        }
    }

    fn extended(&self, size: usize, used: usize, inner: usize) -> i64 {
        let mut sum = 0;

        for part in 0..used {
            let first = self.strong[inner][part] * self.choose[used][part] % self.modulo;
            let second =
                self.twos[part * (size - inner)] * self.distinct[size - inner][used - part] % self.modulo;
            sum = (sum + first * second) % self.modulo;
        }

        sum * self.choose[size][inner] % self.modulo
    }
}

fn main() {
    let (length, bits, modulo) = read_triple();
    let (length, bits) = (length as usize, bits as usize);
    let mut counting = Counting::new(length, bits, modulo);
    counting.fill();
    let mut total = 0;

    for used in 0..=bits {
        let single = if length % 2 == 1 { counting.extended(length, used, length - 1) } else { 0 };
        let count = (counting.strong[length][used] + single) % modulo;
        total = (total + count * counting.choose[bits][used]) % modulo;
    }

    println!("{total}");
}
