use shared::read_pair;

fn main() {
    let (rest, base) = read_pair();
    let mut left = rest;
    let mut digits: Vec<String> = Vec::new();

    while left != 0 {
        let digit = left.rem_euclid(base);
        digits.push(digit.to_string());
        left = -(left - digit) / base;
    }

    println!("{}\n{}", digits.len(), digits.join(" "));
}
