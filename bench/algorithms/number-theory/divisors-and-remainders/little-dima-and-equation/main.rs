use shared::read_triple;

fn digit_sum(value: i64) -> i64 {
    let mut sum = 0;
    let mut rest = value;

    while rest > 0 {
        sum += rest % 10;
        rest /= 10;
    }

    sum
}

fn main() {
    let (a, b, c) = read_triple();
    let mut found: Vec<i64> = (1..=81i64)
        .map(|sum| (sum, b * sum.pow(a as u32) + c))
        .filter(|(sum, value)| *value > 0 && *value < 1_000_000_000 && digit_sum(*value) == *sum)
        .map(|(_, value)| value)
        .collect();
    found.sort();
    let texts: Vec<String> = found.iter().map(|value| value.to_string()).collect();
    println!("{}\n{}", texts.len(), texts.join(" "));
}
