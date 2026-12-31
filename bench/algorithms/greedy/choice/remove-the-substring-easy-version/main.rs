use shared::read_text;

fn main() {
    let text = read_text();
    let part = read_text();
    let mut starts = Vec::new();
    let mut ends = Vec::new();
    let mut place = 0;

    for letter in part.chars() {
        place += text[place..].find(letter).unwrap() + 1;
        starts.push(place);
    }

    place = text.len();

    for letter in part.chars().rev() {
        place = text[..place].rfind(letter).unwrap();
        ends.push(place);
    }

    ends.reverse();
    let between = (1..part.len()).map(|index| ends[index] - starts[index - 1]);
    let outside = ends[0].max(text.len() - starts[part.len() - 1]);
    println!("{}", between.fold(outside, usize::max));
}
