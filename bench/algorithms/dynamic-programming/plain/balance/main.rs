use shared::{read_int, read_text};

const MODULO: i64 = 51_123_987;

fn main() {
    read_int();
    let letters = read_text().trim().as_bytes().to_vec();
    let size = letters.len();
    let most = (size + 2) / 3;
    // The nearest place of each letter from every place on.
    let next = [b'a', b'b', b'c'].map(|letter| {
        let mut places = vec![size; size + 1];

        for place in (0..size).rev() {
            places[place] = if letters[place] == letter { place } else { places[place + 1] };
        }

        places
    });

    let mut total = 0;
    // The ways to use so many letters a (the layer), b and c and to stand on a place.
    let mut layer = vec![vec![vec![0; size + 1]; most + 2]; most + 2];
    layer[0][0][0] = 1;

    for a in 0..=most {
        let mut after = vec![vec![vec![0; size + 1]; most + 2]; most + 2];

        for b in 0..=most {
            for c in 0..=most {
                let is_even = a + b + c == size && a.max(b).max(c) - a.min(b).min(c) <= 1;

                for place in 0..size {
                    let ways = layer[b][c][place] % MODULO;

                    if ways == 0 {
                        continue;
                    }
                    if is_even {
                        total = (total + ways) % MODULO;
                    }

                    after[b][c][next[0][place]] += ways;
                    layer[b + 1][c][next[1][place]] += ways;
                    layer[b][c + 1][next[2][place]] += ways;
                }
            }
        }

        layer = after;
    }

    println!("{total}");
}
