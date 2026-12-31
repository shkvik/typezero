use shared::read_text;

fn main() {
    let (mut eyes, mut mouths, mut faces) = (0, 0, 0);

    for letter in read_text().chars() {
        if letter == 'Q' {
            faces += mouths;
            eyes += 1;
        } else if letter == 'A' {
            mouths += eyes;
        }
    }

    println!("{faces}");
}
