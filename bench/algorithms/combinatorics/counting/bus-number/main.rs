use shared::read_text;

fn factorial(count: i64) -> i64 {
    (1..=count).product()
}

fn orders(taken: &[i64]) -> i64 {
    taken.iter().fold(factorial(taken.iter().sum()), |ways, count| ways / factorial(*count))
}

fn variants(counts: &[i64], taken: &mut Vec<i64>) -> i64 {
    if taken.len() == 10 {
        let mut result = orders(taken);

        if taken[0] > 0 {
            taken[0] -= 1;
            result -= orders(taken);
            taken[0] += 1;
        }

        return result;
    }

    let most = counts[taken.len()];
    let mut total = 0;

    for count in most.min(1)..=most {
        taken.push(count);
        total += variants(counts, taken);
        taken.pop();
    }

    total
}

fn main() {
    let mut counts = [0; 10];

    for digit in read_text().trim().bytes() {
        counts[(digit - b'0') as usize] += 1;
    }

    println!("{}", variants(&counts, &mut Vec::new()));
}
