use shared::read_ints;

fn score_from(holes: &[i64], start: usize) -> i64 {
    let stones = holes[start];

    if stones == 0 {
        return 0;
    }

    (0..14)
        .map(|hole| {
            let distance = (hole + 13 - start) % 14;
            let extra = if (distance as i64) < stones % 14 { 1 } else { 0 };
            (if hole == start { 0 } else { holes[hole] }) + stones / 14 + extra
        })
        .filter(|count| count % 2 == 0)
        .sum()
}

fn main() {
    let holes = read_ints();
    println!("{}", (0..14).map(|start| score_from(&holes, start)).max().unwrap());
}
