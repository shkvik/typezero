use shared::read_pair;

fn main() {
    let (count, chosen) = read_pair();
    println!(
        "{}",
        if count == 1 {
            1
        } else if chosen - 1 >= count - chosen {
            chosen - 1
        } else {
            chosen + 1
        }
    );
}
