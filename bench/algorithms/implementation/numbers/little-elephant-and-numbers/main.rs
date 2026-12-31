use shared::read_text;

fn main() {
    let text = read_text();
    let value: i64 = text.parse().unwrap();
    let has_common = |divisor: i64| divisor.to_string().chars().any(|digit| text.contains(digit));
    let mut good = 0;
    let mut divisor = 1;

    while divisor * divisor <= value {
        if value % divisor == 0 {
            good += has_common(divisor) as i64;

            if divisor != value / divisor {
                good += has_common(value / divisor) as i64;
            }
        }

        divisor += 1;
    }

    println!("{good}");
}
