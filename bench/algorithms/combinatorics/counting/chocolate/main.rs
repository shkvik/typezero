use shared::{read_int, read_ints};

fn main() {
    read_int();
    let mut last = None;
    let mut ways = 0;

    for (index, nut) in read_ints().into_iter().enumerate() {
        if nut == 1 {
            ways = last.map_or(1, |last| ways * (index - last));
            last = Some(index);
        }
    }

    println!("{ways}");
}
