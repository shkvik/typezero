use shared::{read_int, read_ints};

const MODULO: i64 = 998_244_353;

/// The ways to take a number below each bound so that they have the given xor.
fn count_below(bounds: &[i64], xor: i64) -> i64 {
    let mut total = 0;

    for bit in (0..=60).rev() {
        if bounds.iter().fold(xor, |sum, bound| sum ^ bound) >> (bit + 1) != 0 {
            break;
        }

        let whole = 1i64 << bit;
        // The parity of this bit, while all the numbers still go along their bounds, and after one of them is free.
        let mut tight = [1, 0];
        let mut free = [0, 0];

        for bound in bounds {
            let rest = (bound & (whole - 1)) % MODULO;

            if bound >> bit & 1 == 1 {
                let loose = whole % MODULO;
                free = [0, 1].map(|odd| (free[1 - odd] * rest + free[odd] * loose + tight[odd]) % MODULO);
                tight = [tight[1] * rest % MODULO, tight[0] * rest % MODULO];
            } else {
                free = free.map(|ways| ways * rest % MODULO);
                tight = tight.map(|ways| ways * rest % MODULO);
            }
        }

        total += free[(xor >> bit & 1) as usize];
    }

    total % MODULO
}

fn main() {
    read_int();
    let values = read_ints();
    let xor = values.iter().fold(0, |sum, value| sum ^ value);
    let gaps = values.len() - 1;
    let mut total = 0;

    for mask in 0..1usize << gaps {
        let bounds: Vec<i64> = (0..gaps)
            .map(|gap| if mask >> gap & 1 == 1 { values[gap] } else { values[gap + 1] + 1 })
            .collect();
        let count = count_below(&bounds, xor);
        total += if mask.count_ones() % 2 == 0 { count } else { MODULO - count };
    }

    println!("{}", total % MODULO);
}
