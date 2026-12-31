use shared::read_pair;

fn main() {
    let (mut details, modulo) = read_pair();
    let is_stopped = (0..modulo).any(|_| {
        details = 2 * details % modulo;
        details == 0
    });

    println!("{}", if is_stopped { "Yes" } else { "No" });
}
