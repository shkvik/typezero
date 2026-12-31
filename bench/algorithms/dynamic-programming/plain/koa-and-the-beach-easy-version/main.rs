use shared::{read_int, read_ints, read_triple};

fn main() {
    for _ in 0..read_int() {
        let (_, tide, most) = read_triple();
        let period = 2 * tide as usize;
        // The moments of the tide when one can stand in the place.
        let mut is_dry = vec![true; period];

        for depth in read_ints() {
            let mut next = vec![false; period];

            for round in 0..2 * period {
                let time = round % period;
                let before = (time + period - 1) % period;
                let extra = if time <= period / 2 { time } else { period - time };

                if depth + extra as i64 <= most && (is_dry[before] || next[before]) {
                    next[time] = true;
                }
            }

            is_dry = next;
        }

        println!("{}", if is_dry.contains(&true) { "Yes" } else { "No" });
    }
}
