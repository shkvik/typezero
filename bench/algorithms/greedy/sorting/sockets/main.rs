use shared::{read_ints, read_triple};

fn main() {
    let (_, devices, sockets) = read_triple();
    let mut filters = read_ints();
    filters.sort();
    let mut free = sockets;
    let mut used = 0;

    while free < devices {
        let Some(filter) = filters.pop() else {
            println!("-1");

            return;
        };

        free += filter - 1;
        used += 1;
    }

    println!("{used}");
}
