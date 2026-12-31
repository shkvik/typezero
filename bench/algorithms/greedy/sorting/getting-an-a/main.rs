use shared::{read_int, read_ints};

fn main() {
    let count = read_int();
    let mut grades = read_ints();
    grades.sort();
    let mut sum: i64 = grades.iter().sum();
    let mut works = 0;

    while 2 * sum < 9 * count {
        sum += 5 - grades[works];
        works += 1;
    }

    println!("{works}");
}
