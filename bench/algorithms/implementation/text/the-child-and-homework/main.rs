use shared::read_text;

fn main() {
    let lengths: Vec<usize> = (0..4).map(|_| read_text().len() - 2).collect();
    let great: Vec<usize> = (0..4)
        .filter(|own| {
            let others = || (0..4).filter(|other| other != own).map(|other| lengths[other]);
            let is_short = others().all(|other| other >= 2 * lengths[*own]);
            let is_long = others().all(|other| lengths[*own] >= 2 * other);
            is_short || is_long
        })
        .collect();
    println!("{}", if great.len() == 1 { ["A", "B", "C", "D"][great[0]] } else { "C" });
}
