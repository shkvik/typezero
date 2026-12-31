use shared::{read_ints, read_triple};

/// Where a pair of choices leads in some games and how many points both players get there.
type Jump = (usize, i64, i64);

fn wins(own: usize, other: usize) -> i64 {
    ((own + 3 - other) % 3 == 1) as i64
}

fn read_choices() -> Vec<i64> {
    (0..3).flat_map(|_| read_ints()).collect()
}

fn main() {
    let (games, a, b) = read_triple();
    let (alice, bob) = (read_choices(), read_choices());
    let mut jumps: Vec<Jump> = (0..9)
        .map(|state| {
            let goal = (alice[state] - 1) * 3 + bob[state] - 1;
            (goal as usize, wins(state / 3, state % 3), wins(state % 3, state / 3))
        })
        .collect();
    let mut state = ((a - 1) * 3 + b - 1) as usize;
    let (mut first, mut second) = (0, 0);
    let mut left = games;

    while left > 0 {
        if left % 2 == 1 {
            let (goal, one, other) = jumps[state];
            state = goal;
            first += one;
            second += other;
        }

        jumps = jumps
            .iter()
            .map(|&(goal, one, other)| {
                let (last, more, rest) = jumps[goal];
                (last, one + more, other + rest)
            })
            .collect();
        left /= 2;
    }

    println!("{first} {second}");
}
