use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (count, least, most, gap) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let problems = read_ints();
    let mut ways = 0;

    for mask in 1..1 << count {
        let chosen: Vec<i64> = problems
            .iter()
            .enumerate()
            .filter(|(index, _)| mask >> index & 1 == 1)
            .map(|(_, own)| *own)
            .collect();
        let sum: i64 = chosen.iter().sum();
        let spread = chosen.iter().max().unwrap() - chosen.iter().min().unwrap();

        if sum >= least && sum <= most && spread >= gap {
            ways += 1;
        }
    }

    println!("{ways}");
}
