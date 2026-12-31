use shared::read_pair;

fn main() {
    let (a, b) = read_pair();
    let size = a + b;
    let mut count = 0;
    let mut first = 1;

    while first <= size {
        let times = size / first;
        let last = size / times;
        let least_a = (a + times) / (times + 1);
        let least_b = (b + times) / (times + 1);
        let most_a = a / times;
        let most_b = b / times;

        if least_a <= most_a && least_b <= most_b {
            let from = first.max(least_a + least_b);
            let to = last.min(most_a + most_b);
            count += (to - from + 1).max(0);
        }

        first = last + 1;
    }

    println!("{count}");
}
