use shared::read_text;

fn main() {
    read_text();
    let line = read_text();
    let cards = line.trim();
    let counts = ["B", "G", "R"].map(|color| cards.matches(color).count());
    let different = counts.iter().filter(|count| **count > 0).count();
    let is_possible = |count: usize| match different {
        1 => count > 0,
        3 => true,
        _ if cards.len() == 2 => count == 0,
        _ => counts.iter().all(|other| *other < cards.len() - 1) || count < 2,
    };

    let colors: String =
        "BGR".chars().zip(counts).filter(|(_, count)| is_possible(*count)).map(|(color, _)| color).collect();
    println!("{colors}");
}
