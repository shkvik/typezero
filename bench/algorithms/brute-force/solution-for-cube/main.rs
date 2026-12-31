use shared::read_ints;

const TURNS: [[usize; 8]; 6] = [
    [6, 2, 23, 10, 8, 4, 21, 12],
    [5, 1, 24, 9, 7, 3, 22, 11],
    [5, 13, 21, 17, 6, 14, 22, 18],
    [7, 15, 23, 19, 8, 16, 24, 20],
    [3, 17, 10, 16, 4, 19, 9, 14],
    [2, 13, 11, 20, 1, 15, 12, 18],
];

fn is_solved(state: &[i64]) -> bool {
    state.chunks(4).all(|side| side.iter().all(|color| *color == side[0]))
}

fn turned(colors: &[i64], turn: [usize; 8], shift: usize) -> Vec<i64> {
    let mut state = colors.to_vec();

    for (index, place) in turn.iter().enumerate() {
        let start = index - index % 4;
        state[turn[start + (index + shift) % 4] - 1] = colors[place - 1];
    }

    state
}

fn main() {
    let colors = read_ints();
    let can_solve = TURNS
        .iter()
        .any(|turn| is_solved(&turned(&colors, *turn, 1)) || is_solved(&turned(&colors, *turn, 3)));
    println!("{}", if can_solve { "YES" } else { "NO" });
}
