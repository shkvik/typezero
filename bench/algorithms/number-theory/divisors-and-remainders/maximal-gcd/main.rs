use shared::read_pair;

/// The largest divisor of the sum that leaves at least so many parts, 0 if there is none.
fn largest(sum: i64, least: i64) -> i64 {
    let mut best = 0;
    let mut factor = 1;

    while factor * factor <= sum {
        if sum % factor == 0 {
            for (own, parts) in [(factor, sum / factor), (sum / factor, factor)] {
                if parts >= least {
                    best = best.max(own);
                }
            }
        }

        factor += 1;
    }

    best
}

fn main() {
    let (sum, count) = read_pair();
    let least = if count < 200_000 { count * (count + 1) / 2 } else { sum + 1 };
    let divisor = largest(sum, least);

    if divisor == 0 {
        println!("-1");

        return;
    }

    let mut numbers: Vec<String> = (1..count).map(|index| (index * divisor).to_string()).collect();
    numbers.push((sum - divisor * count * (count - 1) / 2).to_string());
    println!("{}", numbers.join(" "));
}
