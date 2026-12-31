use shared::{read_int, read_pair};

fn main() {
    let mut friends = [[false; 5]; 5];

    for _ in 0..read_int() {
        let (first, second) = read_pair();
        friends[first as usize - 1][second as usize - 1] = true;
        friends[second as usize - 1][first as usize - 1] = true;
    }

    let mut has_trio = false;

    for a in 0..5 {
        for b in a + 1..5 {
            for c in b + 1..5 {
                has_trio |= friends[a][b] == friends[b][c] && friends[b][c] == friends[a][c];
            }
        }
    }

    println!("{}", if has_trio { "WIN" } else { "FAIL" });
}
