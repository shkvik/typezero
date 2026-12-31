use shared::read_text;

fn main() {
    let letters = format!("a{}", read_text()).into_bytes();
    let turn = |pair: &[u8]| {
        let distance = (pair[0] as i64 - pair[1] as i64).abs();
        distance.min(26 - distance)
    };

    let turns: i64 = letters.windows(2).map(turn).sum();
    println!("{turns}");
}
