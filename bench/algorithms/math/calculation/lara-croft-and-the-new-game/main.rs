use shared::read_triple;

fn main() {
    let (rows, columns, moves) = read_triple();

    if moves < rows {
        println!("{} 1", moves + 1);

        return;
    }

    let line = (moves - rows) / (columns - 1);
    let place = (moves - rows) % (columns - 1);
    println!("{} {}", rows - line, if line % 2 == 0 { place + 2 } else { columns - place });
}
