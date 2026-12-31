use shared::read_pair;

fn root_up(value: i64) -> i64 {
    let mut root = (value as f64).sqrt() as i64;

    while root * root < value {
        root += 1;
    }

    while root > 0 && (root - 1) * (root - 1) >= value {
        root -= 1;
    }

    root
}

fn main() {
    let (n, m) = read_pair();
    let mut changes = vec![0; 2 * n as usize + 2];
    let mut irrational = 0;

    for b in 1..=n {
        let lowest = (b * b - m).max(0);
        let from = root_up(lowest);
        let squares = b - from;
        irrational += b * b - lowest - squares;

        if squares > 0 {
            changes[1] += 1;
            changes[(b - from + 1) as usize] -= 1;
            changes[(b + from) as usize] += 1;
            changes[2 * b as usize] -= 1;
        }
    }

    let mut covered = 0;
    let mut whole = 0;

    for change in changes {
        covered += change;

        if covered > 0 {
            whole += 1;
        }
    }

    println!("{}", 2 * irrational + whole);
}
