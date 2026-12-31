use shared::read_words;

const STEPS: [usize; 4] = [1, 25, 625, 15625];

struct Game {
    /// The player who has each card.
    owners: [usize; 36],
    /// If the player to move wins; a suit in a state has 0 before its nine is laid, then how far it goes both ways.
    known: Vec<Option<bool>>,
}

impl Game {
    fn moves(&self, state: usize, player: usize) -> Vec<usize> {
        let mut found = Vec::new();

        for (suit, step) in STEPS.iter().enumerate() {
            let own = state / step % 25;
            let is_mine = |rank: usize| self.owners[suit * 9 + rank] == player;

            if own == 0 {
                if is_mine(3) {
                    found.push(state + step);
                }

                continue;
            }

            let (low, high) = ((own - 1) / 6, (own - 1) % 6);

            if low < 3 && is_mine(2 - low) {
                found.push(state + 6 * step);
            }
            if high < 5 && is_mine(4 + high) {
                found.push(state + step);
            }
        }

        found
    }

    fn wins(&mut self, state: usize, player: usize, own: usize, other: usize) -> bool {
        if other == 0 {
            return false;
        }
        if let Some(ready) = self.known[2 * state + player] {
            return ready;
        }

        let next = self.moves(state, player);
        let is_won = if next.is_empty() {
            !self.wins(state, 1 - player, other, own)
        } else {
            next.iter().any(|goal| !self.wins(*goal, 1 - player, other, own - 1))
        };

        self.known[2 * state + player] = Some(is_won);
        is_won
    }
}

fn main() {
    let mut game = Game { owners: [1; 36], known: vec![None; 2 * 390_625] };

    for card in read_words() {
        let place = |all: &str, index: usize| all.find(&card[index..index + 1]).unwrap();
        game.owners[place("CDSH", 1) * 9 + place("6789TJQKA", 0)] = 0;
    }

    println!("{}", if game.wins(0, 0, 18, 18) { "Alice" } else { "Bob" });
}
