use shared::{power, read_triple};

/// The ways to choose some of the kinds, maybe the same ones.
fn repeated(kinds: i64, times: usize, inverses: &[i64], modulo: i64) -> i64 {
    let mut ways = 1;

    for index in 0..times {
        let next = ways * ((kinds + index as i64) % modulo) % modulo;
        ways = next * inverses[index + 1] % modulo;
    }

    ways
}

fn main() {
    let (size, degree, modulo) = read_triple();

    if size <= 2 {
        println!("1");

        return;
    }

    let (size, degree) = (size as usize, degree as usize);
    let inverses: Vec<i64> = (0..=degree as i64).map(|index| power(index, modulo - 2, modulo)).collect();
    // The trees by the size and the children of the root, when all its subtrees are small enough.
    let mut ways = vec![vec![0; degree + 1]; size + 1];
    ways[1][0] = 1;

    for part in 1..=(size - 1) / 2 {
        let kinds = if part == 1 { 1 } else { ways[part][degree - 1] };
        let chosen: Vec<i64> = (0..=degree).map(|times| repeated(kinds, times, &inverses, modulo)).collect();

        for whole in (part + 1..=size).rev() {
            for children in (1..=degree).rev() {
                let mut sum = ways[whole][children];

                for times in (1..=children).take_while(|times| times * part < whole) {
                    sum = (sum + ways[whole - times * part][children - times] * chosen[times]) % modulo;
                }

                ways[whole][children] = sum;
            }
        }
    }

    let mut total = ways[size][degree];

    if size % 2 == 0 {
        total += repeated(ways[size / 2][degree - 1], 2, &inverses, modulo);
    }

    println!("{}", total % modulo);
}
