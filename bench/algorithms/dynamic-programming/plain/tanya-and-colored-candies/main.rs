use shared::{read_ints, read_text, read_triple};

const FAR: i64 = 1_000_000;

fn main() {
    let (count, start, wanted) = read_triple();
    let candies = read_ints();
    let colors = read_text().into_bytes();
    let count = count as usize;
    let mut order: Vec<usize> = (0..count).collect();
    order.sort_by_key(|index| candies[*index]);
    // The least time to come to a box and to have so many candies.
    let mut times = vec![vec![FAR; wanted as usize + 1]; count];
    let mut best = FAR;

    for index in &order {
        let own = candies[*index];
        times[*index][wanted.min(own) as usize] = (*index as i64 + 1 - start).abs();

        for before in order.iter().take_while(|before| candies[**before] < own) {
            if colors[*before] == colors[*index] {
                continue;
            }

            for sum in 0..=wanted {
                let time = times[*before][sum as usize] + index.abs_diff(*before) as i64;
                let goal = &mut times[*index][wanted.min(sum + own) as usize];
                *goal = (*goal).min(time);
            }
        }

        best = best.min(times[*index][wanted as usize]);
    }

    println!("{}", if best >= FAR { -1 } else { best });
}
