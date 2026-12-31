use shared::read_triple;

fn main() {
    let (second, divisor, most) = read_triple();
    let start = divisor - second % divisor;
    let answers: Vec<String> =
        (start..=most - second).step_by(divisor as usize).map(|first| first.to_string()).collect();
    println!("{}", if answers.is_empty() { "-1".to_string() } else { answers.join(" ") });
}
