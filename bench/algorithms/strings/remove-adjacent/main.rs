use shared::{read_int, read_text};

fn main() {
    let size = read_int() as usize;
    let mut letters = read_text().into_bytes();

    for letter in (b'b'..=b'z').rev() {
        let is_removable = |letters: &[u8], place: usize| {
            let is_near = |other: Option<&u8>| other == Some(&(letter - 1));
            letters[place] == letter
                && (is_near(letters.get(place + 1)) || (place > 0 && is_near(letters.get(place - 1))))
        };

        while let Some(place) = (0..letters.len()).find(|place| is_removable(&letters, *place)) {
            letters.remove(place);
        }
    }

    println!("{}", size - letters.len());
}
