use shared::{power, read_triple, Factorials};

/// The orders of letters where the first player loses: the counts of the letters split the bits of the length.
fn losing(length: i64, letters: i64, modulo: i64) -> i64 {
    let factorials = Factorials::new(length, modulo);
    let bits: Vec<i64> = (0..63).map(|bit| 1 << bit).filter(|bit| length & bit != 0).collect();
    let count = bits.len();
    let all = 1usize << count;
    let inverses: Vec<i64> = (0..=count as i64).map(|index| power(index, modulo - 2, modulo)).collect();
    // The sums over the parts of each set of bits, by the size of the part.
    let mut cells = vec![vec![0; count + 1]; all];

    for (mask, row) in cells.iter_mut().enumerate() {
        let value: i64 = (0..count).filter(|index| mask >> index & 1 == 1).map(|index| bits[index]).sum();
        row[mask.count_ones() as usize] = power(factorials.of(value), modulo - 2, modulo);
    }

    for bit in 0..count {
        for mask in (0..all).filter(|mask| mask >> bit & 1 == 1) {
            for rank in 0..=count {
                cells[mask][rank] = (cells[mask][rank] + cells[mask ^ 1 << bit][rank]) % modulo;
            }
        }
    }

    let mut total = 0;

    for (mask, row) in cells.iter().enumerate() {
        // The power of a polynomial, each coefficient from the ones before it.
        let mut own = vec![1];

        for rank in 1..=count {
            let mut sum = 0;

            for part in 1..=rank {
                let factor = letters * part as i64 - (rank - part) as i64;
                sum = (sum + factor * (row[part] * own[rank - part] % modulo)) % modulo;
            }

            own.push(sum.rem_euclid(modulo) * inverses[rank] % modulo);
        }

        let is_even = (count - mask.count_ones() as usize) % 2 == 0;
        total += if is_even { own[count] } else { modulo - own[count] };
    }

    total % modulo * factorials.of(length) % modulo
}

fn main() {
    let (length, letters, modulo) = read_triple();
    let all = power(letters, length, modulo);
    let lost = if length % 2 == 1 { 0 } else { losing(length, letters, modulo) };
    println!("{}", (all - lost + modulo) % modulo);
}
