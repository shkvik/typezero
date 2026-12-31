use shared::read_text;

fn beats(one: &str, other: &str) -> bool {
    matches!((one, other), ("[]", "()") | ("()", "8<") | ("8<", "[]"))
}

fn main() {
    let first = read_text();
    let second = read_text();
    let mut score = 0;

    for place in (0..first.len()).step_by(2) {
        let (one, other) = (&first[place..place + 2], &second[place..place + 2]);
        score += beats(one, other) as i64 - beats(other, one) as i64;
    }
    if score == 0 {
        println!("TIE");
    } else {
        println!("TEAM {} WINS", if score > 0 { 1 } else { 2 });
    }
}
