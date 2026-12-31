use shared::{read_ints, read_pair};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (count, parity) = read_pair();
    let colors = read_ints();
    // Bit 0 of a state is the parity of the paths, the others say if there is an odd vertex of each color.
    let mut states = [0; 8];
    let mut arrows = 1;
    let mut half = 0;
    states[0] = 1;

    for painted in &colors[..count as usize] {
        let mut next = [0; 8];

        for (state, ways) in states.iter().enumerate() {
            for color in (0..2).filter(|color| *painted < 0 || *painted == *color as i64) {
                let is_met = state & 4 >> color != 0;
                next[state ^ 1 | 2 << color] += ways * if is_met { half } else { arrows } % MODULO;

                if is_met {
                    next[state] += ways * half % MODULO;
                }
            }
        }

        states = next.map(|ways| ways % MODULO);
        half = arrows;
        arrows = arrows * 2 % MODULO;
    }

    println!("{}", states.iter().skip(parity as usize).step_by(2).sum::<i64>() % MODULO);
}
