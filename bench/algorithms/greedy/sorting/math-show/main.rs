use shared::{read_ints, read_triple};

fn main() {
    let (tasks, _, minutes) = read_triple();
    let mut times = read_ints();
    times.sort();
    let whole: i64 = times.iter().sum();
    let mut best = 0;

    for done in 0..=tasks.min(minutes / whole) {
        let mut left = minutes - done * whole;
        let mut points = done * (times.len() as i64 + 1);

        for time in &times {
            let count = (left / time).min(tasks - done);
            points += count;
            left -= count * time;
        }

        best = best.max(points);
    }

    println!("{best}");
}
