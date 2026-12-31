use shared::read_pair;

const MODULO: i64 = 998_244_353;

/// The lines where no run of a color is longer than the given one, for the first color fixed.
fn up_to(size: usize, most: usize) -> i64 {
    let mut ways = vec![1];

    for length in 1..=size {
        ways.push(ways[length - most.min(length)..].iter().sum::<i64>() % MODULO);
    }

    ways[size]
}

fn main() {
    let (size, limit) = read_pair();
    let size = size as usize;
    let mut counts = vec![0];
    let mut before = 0;

    for most in 1..=size {
        let own = up_to(size, most);
        counts.push((own - before + MODULO) % MODULO);
        before = own;
    }

    let mut total = 0;

    for row in 1..=size {
        for column in (1..=size).take_while(|column| ((row * column) as i64) < limit) {
            total = (total + counts[row] * counts[column]) % MODULO;
        }
    }

    println!("{}", 2 * total % MODULO);
}
