use shared::{read_pair, Series};
use std::fmt::Write;

/// The power of the equation and its slope, both in the place of a series.
struct Parts {
    power: Vec<i64>,
    slope: Vec<i64>,
}

fn parts_of(series: &Series, root: &[i64], size: usize) -> Parts {
    let grown = series.exponent(root, size);
    let inner = series.product(root, &grown, size);
    let left = series.from_one(&inner);
    let share = series.inverse(&left, size);
    let whole = series.product(&series.product(root, &inner, size), &share, size);
    let wide = series.product(root, &series.sum(&grown, &inner), size);
    let first = series.product(&inner, &left, size);
    let both = series.product(&series.sum(&first, &wide), &share, size);
    Parts { power: series.exponent(&whole, size), slope: series.product(&both, &share, size) }
}

fn shifted(values: &[i64]) -> Vec<i64> {
    let mut result = vec![0];
    result.extend_from_slice(&values[..values.len() - 1]);
    result
}

fn answers(most: usize, modulo: i64) -> Vec<i64> {
    let size = (most + 1).next_power_of_two();
    let series = Series::new(2 * size, modulo);
    let mut root = vec![0, 1];

    while root.len() < size {
        let next = 2 * root.len();
        root.resize(next, 0);
        let parts = parts_of(&series, &root, next);
        let goal = shifted(&parts.power);
        let bend = series.from_one(&series.product(&goal, &parts.slope, next));
        let gap: Vec<i64> =
            goal.iter().zip(&root).map(|(own, value)| (own - value + modulo) % modulo).collect();
        let step = series.product(&gap, &series.inverse(&bend, next), next);
        root = series.sum(&root, &step);
    }

    let parts = parts_of(&series, &root, size);
    let slope = series.product(&shifted(&parts.power), &parts.slope, size);
    series.inverse(&series.product(&parts.power, &series.from_one(&slope), size), size)
}

fn main() {
    let (most, modulo) = read_pair();
    let found = answers(most.max(2) as usize, modulo);
    let mut factorial = 1;
    let mut text = String::new();

    for index in 1..=most {
        factorial = factorial * index % modulo;
        writeln!(text, "{}", factorial * found[index as usize] % modulo).unwrap();
    }

    print!("{text}");
}
