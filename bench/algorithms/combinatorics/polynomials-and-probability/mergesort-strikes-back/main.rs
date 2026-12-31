use shared::read_triple;
use std::collections::BTreeMap;

fn pieces(length: i64, depth: i64) -> BTreeMap<i64, i64> {
    let mut sizes = BTreeMap::from([(length, 1)]);

    for _ in 1..depth {
        let mut next = BTreeMap::new();

        for (size, count) in &sizes {
            if *size <= 1 {
                *next.entry(*size).or_insert(0) += count;
            } else {
                *next.entry(size / 2).or_insert(0) += count;
                *next.entry(size - size / 2).or_insert(0) += count;
            }
        }

        sizes = next;

        if sizes.keys().all(|size| *size == 1) {
            break;
        }
    }

    sizes
}

fn main() {
    let (length, depth, modulo) = read_triple();
    let mut inverses = vec![0, 1];
    let mut harmonic = vec![0, 1];

    for index in 2..=2 * length + 2 {
        let inverse = (modulo - modulo / index) * inverses[(modulo % index) as usize] % modulo;
        inverses.push(inverse);
        harmonic.push((harmonic[index as usize - 1] + inverse) % modulo);
    }

    let half = inverses[2];
    let between = |first: i64, second: i64| {
        let gaps = (1..=first as usize).map(|place| harmonic[place] - harmonic[place + second as usize]);
        (first * second % modulo * half % modulo + gaps.sum::<i64>()).rem_euclid(modulo)
    };

    let sizes: Vec<(i64, i64)> = pieces(length, depth).into_iter().collect();
    let mut total = 0;

    for (index, (size, count)) in sizes.iter().enumerate() {
        let inside = size * (size - 1) / 2 % modulo * half % modulo;
        total = (total + inside * count) % modulo;
        total = (total + count * (count - 1) / 2 % modulo * between(*size, *size)) % modulo;

        for (other, times) in &sizes[index + 1..] {
            total = (total + count * times % modulo * between(*size, *other)) % modulo;
        }
    }

    println!("{total}");
}
