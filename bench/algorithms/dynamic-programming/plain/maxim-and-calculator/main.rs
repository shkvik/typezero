use shared::read_triple;

/// The numbers up to a limit that have only small prime factors, in order.
fn smooth(largest: i64, most: i64) -> Vec<i64> {
    let mut numbers = vec![1];

    for factor in (2..=largest).filter(|factor| (2..*factor).all(|divisor| factor % divisor != 0)) {
        let mut merged = Vec::new();
        let (mut place, mut source) = (0, 0);

        loop {
            let own = numbers.get(place).copied().unwrap_or(most + 1);
            let next = merged.get(source).map_or(most + 1, |value| value * factor);

            if own.min(next) > most {
                break;
            }
            if own < next {
                place += 1;
            } else {
                source += 1;
            }

            merged.push(own.min(next));
        }

        numbers = merged;
    }

    numbers
}

fn main() {
    let (low, high, moves) = read_triple();
    let numbers = smooth(moves, high);
    let mut steps = vec![1000; numbers.len()];
    let mut is_good = vec![false; numbers.len()];
    steps[0] = 0;

    for factor in 2..=moves {
        let mut source = 0;

        for (index, number) in numbers.iter().enumerate() {
            while numbers[source] * factor < *number {
                source += 1;
            }
            if numbers[source] * factor == *number {
                steps[index] = steps[index].min(steps[source] + 1);
                is_good[index] |= steps[index] + factor <= moves;
            }
        }
    }

    println!("{}", (0..numbers.len()).filter(|index| is_good[*index] && numbers[*index] >= low).count());
}
