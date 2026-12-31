use shared::{read_int, read_words};

struct Card {
    is_red: bool,
    red: usize,
    blue: i64,
}

const WIDTH: usize = 121;

fn main() {
    let count = read_int();
    let mut cards = Vec::new();

    for _ in 0..count {
        let words = read_words();
        let number = |index: usize| words[index].parse::<i64>().unwrap();
        cards.push(Card { is_red: words[0] == "R", red: number(1) as usize, blue: number(2) });
    }

    let all = 1usize << count;
    // The most blue tokens that are saved, by the set of cards and the saved red tokens; -1 if it can not be.
    let mut saved = vec![[-1; WIDTH]; all];
    saved[0][0] = 0;

    for mask in 0..all {
        let own = |is_red: bool| {
            cards
                .iter()
                .enumerate()
                .filter(|(index, card)| mask >> index & 1 == 1 && card.is_red == is_red)
                .count()
        };

        let (reds, blues) = (own(true), own(false) as i64);

        for red in 0..WIDTH {
            let blue = saved[mask][red];

            if blue < 0 {
                continue;
            }

            for (index, card) in cards.iter().enumerate().filter(|(index, _)| mask >> index & 1 == 0) {
                let goal = &mut saved[mask | 1 << index][red + reds.min(card.red)];
                *goal = (*goal).max(blue + blues.min(card.blue));
            }
        }
    }

    let all_reds = cards.iter().map(|card| card.red as i64).sum::<i64>();
    let all_blues = cards.iter().map(|card| card.blue).sum::<i64>();
    let last = (0..).zip(saved[all - 1]).filter(|(_, blue)| *blue >= 0);
    println!("{}", last.map(|(red, blue)| (all_reds - red).max(all_blues - blue)).min().unwrap() + count);
}
