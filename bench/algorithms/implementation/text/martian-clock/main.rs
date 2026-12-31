use shared::read_text;

fn to_digits(part: &str) -> Vec<i64> {
    part.chars().map(|digit| digit.to_digit(36).unwrap() as i64).collect()
}

fn value_in(digits: &[i64], radix: i64) -> i64 {
    digits.iter().fold(0, |value, digit| value * radix + digit)
}

fn main() {
    let time = read_text();
    let (hours, minutes) = time.split_once(':').unwrap();
    let (hours, minutes) = (to_digits(hours), to_digits(minutes));
    let is_time = |radix: i64| value_in(&hours, radix) < 24 && value_in(&minutes, radix) < 60;

    if is_time(100) {
        println!("-1");

        return;
    }

    let smallest = hours.iter().chain(&minutes).max().unwrap().max(&1) + 1;
    let radixes: Vec<String> =
        (smallest..).take_while(|radix| is_time(*radix)).map(|radix| radix.to_string()).collect();
    println!("{}", if radixes.is_empty() { String::from("0") } else { radixes.join(" ") });
}
