use shared::read_triple;

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (count, places, favourite) = read_triple();

    if count > places {
        println!("0");

        return;
    }

    let count = count as usize;
    // The ways to open and close so many intervals up to each place.
    let mut states = vec![vec![0; count + 1]; count + 1];
    states[0][0] = 1;

    for place in 1..=places {
        let mut next = vec![vec![0; count + 1]; count + 1];

        for opened in 0..=count {
            for closed in 0..=opened {
                let mut own = 0;

                if opened > 0 {
                    own += states[opened - 1][closed];
                    own += if closed > 0 { states[opened - 1][closed - 1] } else { 0 };
                }
                if place != favourite {
                    own += states[opened][closed];
                    own += if closed > 0 { states[opened][closed - 1] } else { 0 };
                }

                next[opened][closed] = own % MODULO;
            }
        }

        states = next;
    }

    println!("{}", (1..=count as i64).fold(states[count][count], |result, factor| result * factor % MODULO));
}
