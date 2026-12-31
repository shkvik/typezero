use shared::read_pair;

fn divisors_of(value: i64) -> Vec<i64> {
    let mut small = Vec::new();
    let mut large = Vec::new();
    let mut divisor = 1;

    while divisor * divisor <= value {
        if value % divisor == 0 {
            small.push(divisor);

            if divisor * divisor != value {
                large.push(value / divisor);
            }
        }

        divisor += 1;
    }

    small.extend(large.iter().rev());
    small
}

fn main() {
    let (value, place) = read_pair();
    println!("{}", divisors_of(value).get(place as usize - 1).unwrap_or(&-1));
}
