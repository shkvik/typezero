use shared::read_text;

fn main() {
    read_text();
    let commands = read_text();
    let count = |command: char| commands.matches(command).count();
    println!("{}", 2 * (count('L').min(count('R')) + count('U').min(count('D'))));
}
