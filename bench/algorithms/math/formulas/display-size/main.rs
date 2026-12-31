use shared::read_int;

fn main() {
    let pixels = read_int();
    let mut rows = 1;
    let mut size = 1;

    while size * size <= pixels {
        if pixels % size == 0 {
            rows = size;
        }

        size += 1;
    }

    println!("{} {}", rows, pixels / rows);
}
