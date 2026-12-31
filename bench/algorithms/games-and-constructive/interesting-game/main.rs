use shared::read_int;
use std::collections::HashSet;

/// The least number of piles that the first player can split the stones into to win.
fn winning_split(stones: usize) -> Option<usize> {
    let mut prefixes = vec![0];

    for pile in 1..=stones {
        let mut reached = HashSet::new();

        for parts in (2..).take_while(|parts| parts * (parts + 1) / 2 <= pile) {
            let rest = pile - parts * (parts - 1) / 2;

            if rest % parts != 0 {
                continue;
            }

            let xor = prefixes[rest / parts + parts - 1] ^ prefixes[rest / parts - 1];

            if pile == stones && xor == 0 {
                return Some(parts);
            }

            reached.insert(xor);
        }

        let value = (0usize..).find(|value| !reached.contains(value)).unwrap();
        prefixes.push(prefixes[pile - 1] ^ value);
    }

    None
}

fn main() {
    match winning_split(read_int() as usize) {
        Some(parts) => println!("{parts}"),
        None => println!("-1"),
    }
}
