use shared::read_words;

fn main() {
    let words = read_words();
    let wanted: usize = words[1].parse().unwrap();
    let mut zeroes = 0;
    let mut removed = 0;

    for digit in words[0].chars().rev() {
        if zeroes == wanted {
            break;
        }
        if digit == '0' {
            zeroes += 1;
        } else {
            removed += 1;
        }
    }

    println!("{}", if zeroes == wanted { removed } else { words[0].len() - 1 });
}
