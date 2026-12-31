use shared::{read_pair, read_text};

fn main() {
    let (x, y) = read_pair();
    let mut path = vec![(0, 0)];

    for command in read_text().chars() {
        let (a, b) = path[path.len() - 1];
        path.push(match command {
            'U' => (a, b + 1),
            'D' => (a, b - 1),
            'L' => (a - 1, b),
            _ => (a + 1, b),
        });
    }

    let whole = path[path.len() - 1];
    let is_reached = |from: &(i64, i64)| {
        let (dx, dy) = (x - from.0, y - from.1);
        let times = if whole.0 != 0 {
            dx / whole.0
        } else if whole.1 != 0 {
            dy / whole.1
        } else {
            0
        };

        times >= 0 && times * whole.0 == dx && times * whole.1 == dy
    };

    println!("{}", if path.iter().any(is_reached) { "Yes" } else { "No" });
}
