use shared::read_text;

fn main() {
    read_text();
    let (rows, columns) = (read_text(), read_text());
    let ends = |line: &str| (line.chars().next().unwrap(), line.chars().last().unwrap());
    let border = (ends(&rows), ends(&columns));
    let is_cycle = [(('>', '<'), ('^', 'v')), (('<', '>'), ('v', '^'))].contains(&border);
    println!("{}", if is_cycle { "YES" } else { "NO" });
}
