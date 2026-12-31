use shared::read_int;

fn main() {
    let most = read_int();
    let mut counts = [0; 10];

    for number in 1..=most {
        counts[(number as usize - 1) % 9 + 1] += 1;
    }

    let mut mistakes = 0;

    for a in 1..=9 {
        for b in 1..=9 {
            mistakes += counts[a] * counts[b] * counts[(a * b - 1) % 9 + 1];
        }
    }

    let right: i64 = (1..=most).map(|factor| most / factor).sum();
    println!("{}", mistakes - right);
}
