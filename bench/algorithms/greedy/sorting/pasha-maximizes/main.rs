use shared::read_words;

fn main() {
    let words = read_words();
    let mut digits = words[0].clone().into_bytes();
    let mut left: usize = words[1].parse().unwrap();

    for place in 0..digits.len() {
        let reach = &digits[place..digits.len().min(place + left + 1)];
        let best = reach.iter().max().unwrap();
        let offset = reach.iter().position(|digit| digit == best).unwrap();
        digits[place..=place + offset].rotate_right(1);
        left -= offset;
    }

    println!("{}", String::from_utf8(digits).unwrap());
}
