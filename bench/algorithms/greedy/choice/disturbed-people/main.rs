use shared::{read_int, read_ints};

fn main() {
    read_int();
    let mut lights = read_ints();
    let mut turned = 0;

    for index in 1..lights.len() - 1 {
        if lights[index - 1..=index + 1] == [1, 0, 1] {
            lights[index + 1] = 0;
            turned += 1;
        }
    }

    println!("{turned}");
}
