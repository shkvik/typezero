use shared::read_words;

fn main() {
    let words = read_words();
    let maps: i64 = words[0].parse().unwrap();
    let (whole, part) = words[1].split_once('.').unwrap_or((&words[1], ""));
    let wanted: i64 = format!("{whole}{part:0<4}").parse().unwrap();
    let pairs = |count: i64| count * (count - 1) / 2;
    let triples = |count: i64| count * (count - 1) * (count - 2) / 6;
    let is_enough = |studied: &i64| {
        let other = maps - studied;
        let good = 2 * triples(*studied) + 2 * pairs(*studied) * other + studied * pairs(other);
        good * 10_000 >= 2 * triples(maps) * wanted
    };

    println!("{}", (0..=maps).find(is_enough).unwrap());
}
