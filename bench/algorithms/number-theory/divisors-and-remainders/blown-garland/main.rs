use shared::read_text;

fn main() {
    let text = read_text();
    let garland = text.trim();
    let dead = "RBYG".chars().map(|color| {
        let place = garland.find(color).unwrap() % 4;
        garland.bytes().skip(place).step_by(4).filter(|bulb| *bulb == b'!').count().to_string()
    });

    println!("{}", dead.collect::<Vec<_>>().join(" "));
}
