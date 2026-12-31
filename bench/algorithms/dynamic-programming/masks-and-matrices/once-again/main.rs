use shared::{read_ints, read_pair};

fn main() {
    let (size, times) = read_pair();
    let numbers = read_ints();
    let rounds = size.min(times);
    let mut lengths = [0; 301];

    for _ in 0..rounds {
        for number in &numbers {
            let number = *number as usize;
            lengths[number] = lengths[..=number].iter().max().unwrap() + 1;
        }
    }

    let count = |number: &i64| numbers.iter().filter(|other| *other == number).count() as i64;
    let most = numbers.iter().map(count).max().unwrap();
    println!("{}", lengths.iter().max().unwrap() + (times - rounds) * most);
}
