use shared::read_text;

fn main() {
    let cells = read_text();
    let is_possible = ["ABC", "ACB", "BAC", "BCA", "CAB", "CBA"].iter().any(|order| cells.contains(order));
    println!("{}", if is_possible { "Yes" } else { "No" });
}
