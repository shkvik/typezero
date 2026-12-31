use shared::read_ints;

fn main() {
    let cards = read_ints();
    let total: i64 = cards.iter().sum();
    let mut best = total;

    for card in &cards {
        let count = cards.iter().filter(|other| *other == card).count() as i64;

        if count >= 2 {
            best = best.min(total - count.min(3) * card);
        }
    }

    println!("{best}");
}
