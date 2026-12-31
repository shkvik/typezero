use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (boxes, delegations, build, demolish) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let extra = boxes % delegations;
    println!("{}", (extra * demolish).min((delegations - extra) * build));
}
