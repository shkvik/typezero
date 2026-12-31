//! Power series modulo a prime below 2^30, multiplied by the number theoretic transform.

use crate::power;

/// The numbers of the transform are kept times 2^30, so a product needs no division (Montgomery).
const BITS: i64 = 30;
const MASK: i64 = (1 << BITS) - 1;

pub struct Series {
    modulo: i64,
    factor: i64,
    roots: Vec<i64>,
    inverses: Vec<i64>,
}

impl Series {
    /// The size is a power of two, at least twice the length of the longest product.
    pub fn new(size: usize, modulo: i64) -> Series {
        let mut inverse = 1;

        for _ in 0..5 {
            inverse = (inverse * ((2 - modulo * inverse) & MASK)) & MASK;
        }

        let mut base = 2;

        while power(base, (modulo - 1) / 2, modulo) == 1 {
            base += 1;
        }

        let mut roots = vec![0; size];
        let mut half = 1;

        while half < size {
            let step = power(base, (modulo - 1) / (2 * half as i64), modulo);
            let mut root = (1 << BITS) % modulo;

            for index in 0..half {
                roots[half + index] = root;
                root = root * step % modulo;
            }

            half *= 2;
        }

        let mut inverses = vec![0, 1];

        for index in 2..=size as i64 {
            inverses.push((modulo - modulo / index) * inverses[(modulo % index) as usize] % modulo);
        }

        Series { modulo, factor: -inverse & MASK, roots, inverses }
    }

    pub fn product(&self, one: &[i64], other: &[i64], size: usize) -> Vec<i64> {
        let mut first = self.padded(one, size, 2 * size);
        let mut second = self.padded(other, size, 2 * size);

        self.forward(&mut first);
        self.forward(&mut second);

        for (value, factor) in first.iter_mut().zip(&second) {
            *value = self.times(*value, *factor);
        }

        self.restore(&mut first);
        first.truncate(size);

        first
    }

    pub fn inverse(&self, series: &[i64], size: usize) -> Vec<i64> {
        let unit = (1 << BITS) % self.modulo;
        let square = unit * unit % self.modulo;
        let two = 2 * power(unit, self.modulo - 2, self.modulo) % self.modulo;
        let mut result = vec![power(series[0], self.modulo - 2, self.modulo)];
        let mut known = 1;

        while known < size {
            let mut own = self.padded(series, 2 * known, 4 * known);
            let mut next = self.padded(&result, known, 4 * known);

            self.forward(&mut own);
            self.forward(&mut next);

            for (now, value) in next.iter_mut().zip(&own) {
                let left = two - self.times(*value, *now);
                let rest = if left < 0 { left + self.modulo } else { left };

                *now = self.times(self.times(*now, square), rest);
            }

            self.restore(&mut next);
            known *= 2;
            next.truncate(known);
            result = next;
        }

        result
    }

    pub fn exponent(&self, series: &[i64], size: usize) -> Vec<i64> {
        let mut result = vec![1];
        let mut known = 1;

        while known < size {
            known *= 2;

            let slope = self.derivative(&result);
            let log = self.integral(&self.product(&slope, &self.inverse(&result, known), known));
            let mut change = self.padded(series, known, known);

            for (value, own) in change.iter_mut().zip(&log) {
                *value -= own;

                if *value < 0 {
                    *value += self.modulo;
                }
            }

            change[0] = 1;
            result = self.product(&result, &change, known);
        }

        result
    }

    pub fn logarithm(&self, series: &[i64], size: usize) -> Vec<i64> {
        let slope = self.derivative(series);

        self.integral(&self.product(&slope, &self.inverse(series, size), size))
    }

    pub fn power(&self, series: &[i64], exponent: i64, size: usize) -> Vec<i64> {
        self.exponent(&self.scaled(&self.logarithm(series, size), exponent), size)
    }

    pub fn scaled(&self, series: &[i64], factor: i64) -> Vec<i64> {
        let near = factor.rem_euclid(self.modulo);

        series.iter().map(|value| value * near % self.modulo).collect()
    }

    pub fn sum(&self, one: &[i64], other: &[i64]) -> Vec<i64> {
        one.iter().zip(other).map(|(value, added)| (value + added) % self.modulo).collect()
    }

    pub fn from_one(&self, series: &[i64]) -> Vec<i64> {
        let mut result: Vec<i64> = series.iter().map(|value| (self.modulo - value) % self.modulo).collect();

        result[0] = (result[0] + 1) % self.modulo;

        result
    }

    /// The transform of a series, for products that are added up before going back.
    pub fn spectrum(&self, series: &[i64], size: usize) -> Vec<i64> {
        let mut result = self.padded(series, size, size);

        self.forward(&mut result);

        result
    }

    pub fn joined(&self, one: &[i64], other: &[i64]) -> Vec<i64> {
        one.iter().zip(other).map(|(value, factor)| self.times(*value, *factor)).collect()
    }

    /// Turns a product of transforms back into a series.
    pub fn restore(&self, values: &mut [i64]) {
        let mut half = 1;

        while half < values.len() {
            let roots = &self.roots[half..2 * half];

            for block in values.chunks_exact_mut(2 * half) {
                let (low, high) = block.split_at_mut(half);

                for ((a, b), root) in low.iter_mut().zip(high).zip(roots) {
                    let own = self.times(*b, *root);
                    let sum = *a + own;
                    let left = *a - own;

                    *a = if sum >= self.modulo { sum - self.modulo } else { sum };
                    *b = if left < 0 { left + self.modulo } else { left };
                }
            }

            half *= 2;
        }

        let unit = (1 << BITS) % self.modulo;
        let share = power(values.len() as i64, self.modulo - 2, self.modulo);
        let factor = unit * unit % self.modulo * share % self.modulo;

        values[1..].reverse();

        for value in values.iter_mut() {
            *value = self.times(*value, factor);
        }
    }

    fn forward(&self, values: &mut [i64]) {
        let mut half = values.len() / 2;

        while half >= 1 {
            let roots = &self.roots[half..2 * half];

            for block in values.chunks_exact_mut(2 * half) {
                let (low, high) = block.split_at_mut(half);

                for ((a, b), root) in low.iter_mut().zip(high).zip(roots) {
                    let sum = *a + *b;
                    let left = *a - *b + self.modulo;

                    *a = if sum >= self.modulo { sum - self.modulo } else { sum };
                    *b = self.times(left, *root);
                }
            }

            half /= 2;
        }
    }

    fn times(&self, a: i64, b: i64) -> i64 {
        let whole = a * b;
        let part = ((whole & MASK) * self.factor) & MASK;
        let result = (whole + part * self.modulo) >> BITS;

        if result >= self.modulo {
            result - self.modulo
        } else {
            result
        }
    }

    fn padded(&self, series: &[i64], size: usize, whole: usize) -> Vec<i64> {
        let mut result = series[..size.min(series.len())].to_vec();

        result.resize(whole, 0);

        result
    }

    fn derivative(&self, series: &[i64]) -> Vec<i64> {
        let mut result: Vec<i64> =
            (1..series.len()).map(|index| series[index] * index as i64 % self.modulo).collect();

        result.push(0);

        result
    }

    fn integral(&self, series: &[i64]) -> Vec<i64> {
        let mut result = vec![0];

        for index in 1..series.len() {
            result.push(series[index - 1] * self.inverses[index] % self.modulo);
        }

        result
    }
}
