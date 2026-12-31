//! What the solutions in Rust and Rattle share: reading the input, powers modulo a number, binomials, series.

mod series;

pub use series::Series;

pub fn read_text() -> String {
    let mut line = String::new();

    std::io::stdin().read_line(&mut line).unwrap();

    line.trim().to_string()
}

pub fn read_words() -> Vec<String> {
    read_text().split_whitespace().map(String::from).collect()
}

pub fn read_ints() -> Vec<i64> {
    read_text().split_whitespace().map(|word| word.parse().unwrap_or(0)).collect()
}

pub fn read_int() -> i64 {
    at(&read_ints(), 0)
}

pub fn read_pair() -> (i64, i64) {
    let numbers = read_ints();

    (at(&numbers, 0), at(&numbers, 1))
}

pub fn read_triple() -> (i64, i64, i64) {
    let numbers = read_ints();

    (at(&numbers, 0), at(&numbers, 1), at(&numbers, 2))
}

/// The number at an index, 0 outside of the list.
pub fn at(list: &[i64], index: i64) -> i64 {
    if index < 0 {
        return 0;
    }

    list.get(index as usize).copied().unwrap_or(0)
}

pub fn power(base: i64, exponent: i64, modulo: i64) -> i64 {
    let mut result = 1 % modulo;
    let mut square = base % modulo;
    let mut left = exponent;

    while left > 0 {
        if left % 2 == 1 {
            result = result * square % modulo;
        }

        square = square * square % modulo;
        left /= 2;
    }

    result
}

pub struct Factorials {
    direct: Vec<i64>,
    inverse: Vec<i64>,
    modulo: i64,
}

impl Factorials {
    pub fn new(size: i64, modulo: i64) -> Factorials {
        let mut direct = vec![1];
        let mut inverse = Vec::new();

        for index in 1..=size {
            direct.push(direct[index as usize - 1] * index % modulo);
        }

        let mut last = power(direct[size as usize], modulo - 2, modulo);

        for index in (0..=size).rev() {
            inverse.push(last);
            last = last * index % modulo;
        }

        inverse.reverse();

        Factorials { direct, inverse, modulo }
    }

    pub fn of(&self, size: i64) -> i64 {
        self.direct[size as usize]
    }

    /// Ways to take some of all the things in order.
    pub fn arrange(&self, all: i64, taken: i64) -> i64 {
        if taken < 0 || taken > all {
            return 0;
        }

        self.direct[all as usize] * self.inverse[(all - taken) as usize] % self.modulo
    }

    /// Ways to take some of all the things in any order.
    pub fn choose(&self, all: i64, taken: i64) -> i64 {
        if taken < 0 || taken > all {
            return 0;
        }

        self.arrange(all, taken) * self.inverse[taken as usize] % self.modulo
    }
}
