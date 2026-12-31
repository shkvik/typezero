use shared::{read_ints, read_pair};

fn main() {
    let (_, total) = read_pair();
    let times = read_ints();

    for index in 0..times.len() {
        let mut before = times[..index].to_vec();
        let mut sum = times[..=index].iter().sum::<i64>();
        let mut count = 0;
        before.sort();

        while sum > total {
            sum -= before.pop().unwrap();
            count += 1;
        }

        print!("{count} ");
    }

    println!();
}
