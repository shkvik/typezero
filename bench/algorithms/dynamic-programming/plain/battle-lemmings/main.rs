use shared::{read_int, read_ints};

const FAR: usize = 1_000_000;

fn pairs(count: usize) -> usize {
    count * count.saturating_sub(1) / 2
}

fn main() {
    let size = read_int() as usize;
    let lemmings = read_ints();
    let shields: Vec<usize> = (0..size).filter(|index| lemmings[*index] == 1).collect();
    let most = pairs(size);
    // The pairs without a shield between them by the first free place and the moves that are used.
    let mut open = vec![vec![FAR; most + 1]; size + 1];
    open[0][0] = 0;

    for (index, shield) in shields.iter().enumerate() {
        let mut next = vec![vec![FAR; most + 1]; size + 1];

        for before in index..=size {
            for place in before..size {
                let cost = place.abs_diff(*shield);
                let gap = pairs(place - before);

                for spent in cost..=most {
                    let own = open[before][spent - cost] + gap;
                    next[place + 1][spent] = next[place + 1][spent].min(own);
                }
            }
        }

        open = next;
    }

    let all = pairs(size - shields.len());
    let mut best = FAR;
    let mut answers = Vec::new();

    for spent in 0..=most {
        for last in 0..=size {
            best = best.min(open[last][spent] + pairs(size - last));
        }

        answers.push((all - best).to_string());
    }

    println!("{}", answers.join(" "));
}
