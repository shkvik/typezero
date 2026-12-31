use shared::read_int;

fn main() {
    let size = read_int() as usize;
    println!("{}", (size * size + 1) / 2);

    for row in 0..size {
        let line: String = (0..size).map(|column| if (row + column) % 2 == 0 { 'C' } else { '.' }).collect();
        println!("{line}");
    }
}
