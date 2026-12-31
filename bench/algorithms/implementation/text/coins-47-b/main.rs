use shared::read_text;

fn main() {
    let mut heavier = [0; 3];

    for _ in 0..3 {
        let result = read_text().into_bytes();
        let winner = if result[1] == b'>' { result[0] } else { result[2] };
        heavier[(winner - b'A') as usize] += 1;
    }

    let order: String = (0..3)
        .filter_map(|wins| heavier.iter().position(|own| *own == wins))
        .map(|coin| ["A", "B", "C"][coin])
        .collect();
    println!("{}", if order.len() == 3 { &order } else { "Impossible" });
}
