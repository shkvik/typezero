use shared::{read_int, read_text};
use std::collections::HashMap;

/// All the sums and products are taken modulo 2^64.
struct Splits {
    men: usize,
    /// For each length of a line and each set of men the lines of men who know their neighbours, inside of the set.
    groups: Vec<Vec<u64>>,
    totals: HashMap<Vec<usize>, u64>,
}

impl Splits {
    /// Goes over all the ways to split the men into lines, the lengths in order.
    fn split(&mut self, parts: &mut Vec<usize>, product: &[u64], rest: usize, least: usize) {
        let mut sum = 0u64;

        for (mask, (own, last)) in product.iter().zip(&self.groups[rest]).enumerate() {
            let value = own.wrapping_mul(*last);
            let is_even = (self.men - mask.count_ones() as usize) % 2 == 0;
            sum = if is_even { sum.wrapping_add(value) } else { sum.wrapping_sub(value) };
        }

        parts.push(rest);
        self.totals.insert(parts.clone(), sum);
        parts.pop();

        for part in least..=rest / 2 {
            let next: Vec<u64> =
                product.iter().zip(&self.groups[part]).map(|(own, more)| own.wrapping_mul(*more)).collect();
            parts.push(part);
            self.split(parts, &next, rest - part, part);
            parts.pop();
        }
    }
}

fn groups_of(knows: &[usize]) -> Vec<Vec<u64>> {
    let men = knows.len();
    let mut paths = vec![0u64; men << men];
    let mut groups = vec![vec![0u64; 1 << men]; men + 1];

    for man in 0..men {
        paths[(1 << man) * men + man] = 1;
    }

    for mask in 1usize..1 << men {
        for last in 0..men {
            let count = paths[mask * men + last];

            if count == 0 {
                continue;
            }

            groups[mask.count_ones() as usize][mask] += count;

            for next in (0..men).filter(|next| knows[last] & !mask & 1 << next != 0) {
                paths[(mask | 1 << next) * men + next] += count;
            }
        }
    }

    for group in &mut groups {
        for bit in 0..men {
            for mask in (0..1usize << men).filter(|mask| mask >> bit & 1 == 1) {
                group[mask] = group[mask].wrapping_add(group[mask ^ 1 << bit]);
            }
        }
    }

    groups
}

fn main() {
    let men = read_int() as usize;
    let mut knows = Vec::new();

    for _ in 0..men {
        knows.push(
            read_text()
                .trim()
                .bytes()
                .enumerate()
                .map(|(index, bit)| ((bit == b'1') as usize) << index)
                .sum(),
        );
    }

    let mut splits = Splits { men, groups: groups_of(&knows), totals: HashMap::new() };
    splits.split(&mut Vec::new(), &vec![1; 1 << men], men, 1);
    // The lines where the neighbours of the ones know each other, the others may too.
    let mut answers = Vec::new();

    for code in 0..1usize << (men - 1) {
        let mut parts = Vec::new();
        let mut run = 1;

        for place in 0..men - 1 {
            if code >> place & 1 == 1 {
                run += 1;
            } else {
                parts.push(run);
                run = 1;
            }
        }

        parts.push(run);
        parts.sort();
        answers.push(splits.totals[&parts]);
    }

    for bit in 0..men - 1 {
        for code in (0..answers.len()).filter(|code| code >> bit & 1 == 0) {
            answers[code] = answers[code].wrapping_sub(answers[code | 1 << bit]);
        }
    }

    let texts: Vec<String> = answers.iter().map(|answer| answer.to_string()).collect();
    println!("{}", texts.join(" "));
}
