use shared::read_words;

fn main() {
    let hand = read_words();
    let mut best = 3;

    for suit in ['m', 'p', 's'] {
        let has = |rank: usize| hand.iter().filter(|tile| **tile == format!("{rank}{suit}")).count();

        for rank in 1..=9 {
            best = best.min(3 - has(rank));

            if rank <= 7 {
                let kinds = (rank..rank + 3).filter(|one| has(*one) > 0).count();
                best = best.min(3 - kinds);
            }
        }
    }

    println!("{best}");
}
