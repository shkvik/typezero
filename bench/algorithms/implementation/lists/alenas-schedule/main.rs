use shared::{read_int, read_ints};

fn main() {
    read_int();
    let pairs = read_ints();
    let first = pairs.iter().position(|pair| *pair == 1);
    let last = pairs.iter().rposition(|pair| *pair == 1);
    let mut count = 0;

    if let (Some(first), Some(last)) = (first, last) {
        for index in first..=last {
            if pairs[index] == 1 || (pairs[index - 1] == 1 && pairs[index + 1] == 1) {
                count += 1;
            }
        }
    }

    println!("{count}");
}
