use shared::read_text;

fn main() {
    let top = read_text();
    let bottom = read_text();
    let mut before = 0;
    let mut count = 0;

    for (up, down) in top.trim().bytes().zip(bottom.trim().bytes()) {
        let now = (up == b'0') as i64 + (down == b'0') as i64;

        if before + now >= 3 {
            count += 1;
            before = before + now - 3;
        } else {
            before = now;
        }
    }

    println!("{count}");
}
