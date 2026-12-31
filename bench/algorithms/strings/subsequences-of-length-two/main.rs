use shared::{read_pair, read_text};

fn main() {
    let (size, moves) = read_pair();
    let text = read_text().into_bytes();
    let pair = read_text().into_bytes();
    let (first, second) = (pair[0], pair[1]);

    if first == second {
        let own = text.iter().filter(|letter| **letter == first).count() as i64;
        let count = size.min(own + moves);
        println!("{}", count * (count - 1) / 2);

        return;
    }

    let (size, moves) = (size as usize, moves as usize);
    let mut states = vec![vec![-1; size + 1]; moves + 1];
    states[0][0] = 0;

    for letter in text {
        let mut next = states.clone();
        let mut raise = |used: usize, firsts: usize, value: i64| {
            if used <= moves {
                next[used][firsts] = value.max(next[used][firsts]);
            }
        };

        for used in 0..=moves {
            for firsts in 0..=size {
                let own = states[used][firsts];

                if own >= 0 {
                    raise(used + (letter != first) as usize, firsts + 1, own);
                    raise(used + (letter != second) as usize, firsts, own + firsts as i64);
                }
            }
        }

        states = next;
    }

    println!("{}", states.iter().flatten().max().unwrap());
}
