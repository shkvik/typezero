use shared::{read_int, read_text};

fn main() {
    read_int();
    let mut longest = 0;
    let mut inside = 0;

    for (index, part) in read_text().split(['(', ')']).enumerate() {
        let words = part.split('_').filter(|word| !word.is_empty());

        if index % 2 == 1 {
            inside += words.count();
        } else {
            longest = words.map(|word| word.len()).fold(longest, usize::max);
        }
    }

    println!("{longest} {inside}");
}
