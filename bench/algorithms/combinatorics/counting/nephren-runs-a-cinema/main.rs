use shared::read_ints;

fn inverse(value: i64, modulo: i64) -> i64 {
    let (mut a, mut b, mut x, mut y) = (value, modulo, 1, 0);

    while b != 0 {
        let share = a / b;
        (a, b) = (b, a - share * b);
        (x, y) = (y, x - share * y);
    }

    x.rem_euclid(modulo)
}

/// A prime factor of the modulo with its powers and its exponents in the factorials.
struct Prime {
    value: i64,
    powers: Vec<i64>,
    exponents: Vec<usize>,
}

/// Binomials modulo any number: the primes of the modulo are kept apart from the factorials.
struct Binomials {
    modulo: i64,
    primes: Vec<Prime>,
    direct: Vec<i64>,
    turned: Vec<i64>,
}

fn primes_of(modulo: i64, count: usize) -> Vec<Prime> {
    let mut values = Vec::new();
    let mut left = modulo;
    let mut factor = 2;

    while factor * factor <= left {
        if left % factor == 0 {
            values.push(factor);
        }

        while left % factor == 0 {
            left /= factor;
        }

        factor += 1;
    }
    if left > 1 {
        values.push(left);
    }

    let mut primes = Vec::new();

    for value in values {
        let mut powers = vec![1 % modulo];

        for index in 0..count {
            powers.push(powers[index] * value % modulo);
        }

        primes.push(Prime { value, powers, exponents: vec![0] });
    }

    primes
}

impl Binomials {
    fn new(modulo: i64, count: usize) -> Binomials {
        let mut primes = primes_of(modulo, count);
        let mut rests = vec![1];
        let mut direct = vec![1 % modulo];

        for number in 1..=count {
            let mut rest = number as i64;

            for prime in &mut primes {
                let mut times = prime.exponents[number - 1];

                while rest % prime.value == 0 {
                    rest /= prime.value;
                    times += 1;
                }

                prime.exponents.push(times);
            }

            rests.push(rest % modulo);
            direct.push(direct[number - 1] * rests[number] % modulo);
        }

        let mut turned = vec![1 % modulo; count + 1];
        turned[count] = inverse(direct[count], modulo);

        for number in (0..count).rev() {
            turned[number] = turned[number + 1] * rests[number + 1] % modulo;
        }

        Binomials { modulo, primes, direct, turned }
    }

    fn choose(&self, all: i64, taken: i64) -> i64 {
        if taken < 0 || taken > all {
            return 0;
        }

        let (all, taken) = (all as usize, taken as usize);
        let rest = all - taken;
        let mut result =
            self.direct[all] * self.turned[taken] % self.modulo * self.turned[rest] % self.modulo;
        for prime in &self.primes {
            let own = prime.exponents[all] - prime.exponents[taken] - prime.exponents[rest];
            result = result * prime.powers[own] % self.modulo;
        }

        result
    }
}

fn main() {
    let numbers = read_ints();
    let (count, modulo, low, high) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let binomials = Binomials::new(modulo, count as usize);
    let mut answer = 0;

    for paying in 0..=count {
        let from = low + ((paying - low) & 1);
        let to = high.min(paying) - ((high.min(paying) - paying) & 1);

        if from <= to {
            let first = binomials.choose(paying, (paying - from) / 2);
            let second = binomials.choose(paying, (paying - to) / 2 - 1);
            answer =
                (answer + binomials.choose(count, paying) * ((first - second + modulo) % modulo)) % modulo;
        }
    }

    println!("{}", answer % modulo);
}
