use shared::{read_int, read_text};

type Map = Vec<Vec<char>>;

fn turned(map: &Map) -> Map {
    (0..map.len()).map(|column| map.iter().rev().map(|row| row[column]).collect()).collect()
}

fn main() {
    let size = read_int();
    let read_map = || -> Map { (0..size).map(|_| read_text().chars().collect()).collect() };
    let mut first = read_map();
    let second = read_map();
    let flipped: Map = second.iter().rev().cloned().collect();
    let mut is_same = false;

    for _ in 0..4 {
        is_same |= first == second || first == flipped;
        first = turned(&first);
    }

    println!("{}", if is_same { "Yes" } else { "No" });
}
