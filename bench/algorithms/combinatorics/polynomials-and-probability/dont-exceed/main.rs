use shared::{power, read_int, read_text};

const MODULO: i64 = 998_244_353;
const UNIT: i64 = 1_000_000;

fn read_micros() -> i64 {
    let text = read_text();
    let (whole, part) = text.trim().split_once('.').unwrap_or((text.trim(), ""));
    format!("{whole}{part:0<6}").parse().unwrap()
}

fn integral(poly: &[i64], inverses: &[i64]) -> Vec<i64> {
    let mut result = vec![0];
    result.extend(poly.iter().zip(&inverses[1..]).map(|(value, share)| value * share % MODULO));
    result
}

fn value_at(poly: &[i64], place: i64) -> i64 {
    poly.iter().rev().fold(0, |value, own| (value * place + own) % MODULO)
}

fn main() {
    let count = read_int() as usize;
    let limits: Vec<i64> = (0..count).map(|_| read_micros()).collect();
    let mut offsets: Vec<i64> = limits.iter().map(|limit| limit % UNIT).collect();
    offsets.push(0);
    offsets.sort();
    offsets.dedup();
    let parts = offsets.len();
    let segments = count * parts;
    let mut inverses = vec![0];

    for index in 1..=count as i64 + 2 {
        inverses.push(power(index, MODULO - 2, MODULO));
    }

    let unit = power(UNIT, MODULO - 2, MODULO);
    let start = |index: usize| (index / parts) as i64 * UNIT + offsets[index % parts];
    let width = |index: usize| (start(index + 1) - start(index)) * unit % MODULO;
    // The density of the sum is a polynomial on each of the segments.
    let mut density: Vec<Vec<i64>> = (0..segments)
        .map(|index| if index < parts && start(index + 1) <= limits[0] { vec![1] } else { vec![] })
        .collect();
    for limit in &limits[1..] {
        let sums: Vec<Vec<i64>> = density.iter().map(|poly| integral(poly, &inverses)).collect();
        let wholes: Vec<i64> =
            sums.iter().enumerate().map(|(index, poly)| value_at(poly, width(index))).collect();
        density = Vec::new();

        for index in 0..segments {
            if start(index + 1) > *limit {
                density.push(vec![]);
                continue;
            }

            let mut result = sums[index].clone();

            if index >= parts {
                let before = &sums[index - parts];
                result.resize(result.len().max(before.len()), 0);

                for (value, old) in result.iter_mut().zip(before) {
                    *value = (*value + MODULO - old) % MODULO;
                }
            }

            let inside: i64 = wholes[index.max(parts) - parts..index].iter().sum();
            result[0] = (result[0] + inside) % MODULO;
            density.push(result);
        }
    }

    let mut total = 0;

    for (index, poly) in density.iter().enumerate() {
        total += value_at(&integral(poly, &inverses), width(index));
    }

    println!("{}", total % MODULO);
}
