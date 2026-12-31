use shared::read_text;

fn main() {
    let mut next = b'a';
    let mut is_possible = true;

    for letter in read_text().bytes() {
        is_possible &= letter <= next;

        if letter == next {
            next += 1;
        }
    }

    println!("{}", if is_possible { "YES" } else { "NO" });
}
