use shared::read_triple;

fn main() {
    let (spots, height, limits) = read_triple();
    let mut heights = vec![height; spots as usize];

    for _ in 0..limits {
        let (from, to, most) = read_triple();

        for own in &mut heights[from as usize - 1..to as usize] {
            *own = most.min(*own);
        }
    }

    println!("{}", heights.iter().map(|own| own * own).sum::<i64>());
}
