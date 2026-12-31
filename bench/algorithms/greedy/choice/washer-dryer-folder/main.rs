use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (pieces, machines, times) = (numbers[0], &numbers[1..4], &numbers[4..7]);
    let mut starts: Vec<i64> = Vec::new();

    for index in 0..pieces {
        let after = (0..3).map(|kind| {
            let before = index - machines[kind];

            if before >= 0 {
                starts[before as usize] + times[kind]
            } else {
                0
            }
        });

        starts.push(after.max().unwrap());
    }

    println!("{}", starts[pieces as usize - 1] + times.iter().sum::<i64>());
}
