use shared::{read_ints, read_pair};

fn main() {
    let (_, colors) = read_pair();
    let knights = read_ints();
    let wanted = read_ints();
    let size = wanted.iter().sum::<i64>() as usize;
    let is_possible = knights.windows(size).any(|part| {
        let mut counts = vec![0; colors as usize];

        for color in part {
            counts[*color as usize - 1] += 1;
        }

        counts == wanted
    });

    println!("{}", if is_possible { "YES" } else { "NO" });
}
