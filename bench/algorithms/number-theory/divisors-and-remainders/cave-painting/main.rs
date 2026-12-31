use shared::read_pair;

fn main() {
    let (number, limit) = read_pair();
    let mut divisor = 1;

    while divisor <= limit && number % divisor == divisor - 1 {
        divisor += 1;
    }

    println!("{}", if divisor > limit { "Yes" } else { "No" });
}
