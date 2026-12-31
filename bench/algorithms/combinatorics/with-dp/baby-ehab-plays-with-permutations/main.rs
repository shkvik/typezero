use shared::{power, read_pair};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (size, most) = read_pair();
    let swaps = most as usize;
    // The permutations that move all of some numbers, by the number of swaps they need.
    let mut moved = vec![vec![0; swaps + 1]; 2 * swaps + 1];
    let mut choices = vec![1];
    moved[0][0] = 1;

    for count in 1..=2 * swaps {
        let own = count as i64;
        let next = choices[count - 1] * (size - own + 1).max(0) % MODULO;
        choices.push(next * power(own, MODULO - 2, MODULO) % MODULO);

        for swap in 1..=swaps {
            let paired = if count >= 2 { moved[count - 2][swap - 1] } else { 0 };
            moved[count][swap] = (own - 1) * ((moved[count - 1][swap - 1] + paired) % MODULO) % MODULO;
        }
    }

    let mut exact: Vec<i64> = Vec::new();

    for swap in 0..=swaps {
        let total =
            choices.iter().zip(&moved).fold(0, |total, (ways, row)| (total + ways * row[swap]) % MODULO);
        let earlier = if swap >= 2 { exact[swap - 2] } else { 0 };
        exact.push((total + earlier) % MODULO);
    }

    let texts: Vec<String> = exact[1..].iter().map(|value| value.to_string()).collect();
    println!("{}", texts.join(" "));
}
