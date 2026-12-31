use shared::read_text;

fn main() {
    let text = read_text();
    let parts: Vec<&str> = text.split('@').collect();
    let last = parts.len() - 1;
    let is_good = last > 0
        && !parts[0].is_empty()
        && !parts[last].is_empty()
        && parts[1..last].iter().all(|part| part.len() >= 2);
    if !is_good {
        println!("No solution");

        return;
    }

    print!("{}", parts[0]);

    for part in &parts[1..last] {
        print!("@{},{}", &part[..1], &part[1..]);
    }

    println!("@{}", parts[last]);
}
