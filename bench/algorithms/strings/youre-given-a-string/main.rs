use shared::read_text;

fn main() {
    let text = read_text();
    let mut best = 0;

    for from in 0..text.len() {
        for to in from + 1..=text.len() {
            if text[from + 1..].contains(&text[from..to]) {
                best = best.max(to - from);
            }
        }
    }

    println!("{best}");
}
