use shared::read_int;

const MODULO: i64 = 1_000_000_007;

/// The ways to choose one path in a house of such a height.
fn paths_in(height: usize) -> i64 {
    // The ways to choose so many paths that do not touch.
    let mut ways = vec![1, 1];

    for level in 2..=height {
        let most = height - level + 2;
        let mut both = vec![0; most + 1];

        for (left, first) in ways.iter().enumerate() {
            for (right, second) in ways.iter().enumerate().take((most + 1).saturating_sub(left)) {
                both[left + right] += first * second % MODULO;
            }
        }

        let mut next = vec![0; most + 2];

        for (count, sum) in both.iter().enumerate() {
            let pairs = sum % MODULO;
            let size = count as i64;
            next[count] += pairs * (2 * size + 1);
            next[count + 1] += pairs;

            if count > 0 {
                next[count - 1] += pairs * (size * (size - 1) % MODULO);
            }
        }

        next.pop();
        ways = next.into_iter().map(|value| value % MODULO).collect();
    }

    ways[1]
}

fn main() {
    println!("{}", paths_in(read_int() as usize));
}
