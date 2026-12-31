use shared::{read_pair, read_text};

fn main() {
    let (_, wanted) = read_pair();
    let mut letters = read_text().into_bytes();
    letters.sort();
    let mut last = 0;
    let mut taken = 0;
    let mut sum = 0;

    for letter in letters {
        if taken < wanted && letter >= last + 2 {
            last = letter;
            taken += 1;
            sum += (letter - b'a') as i64 + 1;
        }
    }

    println!("{}", if taken == wanted { sum } else { -1 });
}
