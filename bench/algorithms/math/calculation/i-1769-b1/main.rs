use shared::{read_int, read_ints};

fn main() {
    read_int();
    let files = read_ints();
    let total: i64 = files.iter().sum();
    let mut seen = [false; 101];
    let mut copied = 0;
    seen[0] = true;

    for file in files {
        for own in 1..=file {
            copied += 1;
            let percent = 100 * own / file;

            if percent == 100 * copied / total {
                seen[percent as usize] = true;
            }
        }
    }

    for percent in 0..=100 {
        if seen[percent] {
            println!("{percent}");
        }
    }
}
