use shared::read_text;

fn main() {
    read_text();
    let commands = read_text();
    let mut returns = 0;

    for from in 0..commands.len() {
        let (mut x, mut y) = (0, 0);

        for command in commands[from..].chars() {
            match command {
                'R' => x += 1,
                'L' => x -= 1,
                'U' => y += 1,
                _ => y -= 1,
            }
            if (x, y) == (0, 0) {
                returns += 1;
            }
        }
    }

    println!("{returns}");
}
